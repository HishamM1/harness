#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'U'
usage:
  api.sh call <role|-> <METHOD> <path> [<json-body>|@<file>] [-- <extra curl args>...]
  api.sh twice <role|-> <METHOD> <path> [<json-body>|@<file>]
  api.sh summary
env:
  E2E_BASE          base URL (required)
  E2E_TOKENS        file of role=token lines (required unless role is -)
  E2E_OUT           JSONL file to append to (required)
  E2E_AUTH_HEADER   header template, default "Authorization: Bearer {token}"
  E2E_SLOW_MS       summary lists calls at or over this many ms, default 1000
U
}

die() { echo "api.sh: $*" >&2; exit 1; }

need_env() {
  for v in "$@"; do
    [[ -n "${!v:-}" ]] || { echo "api.sh: missing env var $v" >&2; usage; exit 1; }
  done
}

now_ms() { echo $(( $(date +%s%N) / 1000000 )); }

header_value() {
  { grep -i "^$2:" "$1" || true; } | tail -n 1 | cut -d: -f2- | tr -d '\r' | sed 's/^[[:space:]]*//'
}

load_auth() {
  AUTH_FILE=""
  [[ "$ROLE" == "-" ]] && return 0
  [[ -f "$E2E_TOKENS" ]] || die "tokens file not found: $E2E_TOKENS"
  local line token="" found=0
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" == "$ROLE="* ]]; then token=${line#"$ROLE="}; found=1; break; fi
  done < "$E2E_TOKENS"
  [[ $found -eq 1 ]] || die "unknown role: $ROLE"
  local tpl=${E2E_AUTH_HEADER:-"Authorization: Bearer {token}"}
  AUTH_FILE="$WORK/auth"
  (umask 077; printf '%s\n' "${tpl//\{token\}/$token}" > "$AUTH_FILE")
}

attempt() {
  local rec=$1 concurrent=$2
  local hdr="$WORK/h.$RANDOM$RANDOM" bodyf="$WORK/b.$RANDOM$RANDOM" err="$WORK/e.$RANDOM$RANDOM"
  local args=(-sS --max-time 30 -X "$METHOD" -H "Accept: application/json" -D "$hdr" -o "$bodyf" -w '%{http_code}')
  [[ -n "$AUTH_FILE" ]] && args+=(-H "@$AUTH_FILE")
  local req_body=""
  if [[ -n "$BODY" ]]; then
    args+=(-H "Content-Type: application/json" --data-binary "$BODY")
    if [[ "$BODY" == @* ]]; then
      [[ -f "${BODY#@}" ]] || die "body file not found: ${BODY#@}"
      req_body=$(cat "${BODY#@}")
    else
      req_body=$BODY
    fi
  fi
  local t0 t1 status rid="" body v h
  t0=$(now_ms)
  if status=$(curl "${args[@]}" "${EXTRA[@]}" "$E2E_BASE$PATH_" 2>"$err"); then
    t1=$(now_ms)
    body=$(cat "$bodyf")
    for h in x-request-id request-id x-correlation-id x-amzn-requestid cf-ray; do
      v=$(header_value "$hdr" "$h")
      if [[ -n "$v" ]]; then rid=$v; break; fi
    done
    RETRY_AFTER=$(header_value "$hdr" retry-after)
  else
    t1=$(now_ms)
    status=0
    body=$(cat "$err")
    RETRY_AFTER=""
    FAILED=1
  fi
  STATUS=$((10#$status))
  local ms=$((t1 - t0))
  jq -nc --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" --arg role "$ROLE" --arg method "$METHOD" \
    --arg path "$PATH_" --argjson status "$STATUS" --argjson ms "$ms" --arg rid "${rid:--}" \
    --arg rb "$req_body" --arg body "$body" --argjson concurrent "$concurrent" '
    {ts:$ts, role:$role, method:$method, path:$path, status:$status, ms:$ms, request_id:$rid,
     request_body:(if $rb == "" then null else $rb[0:300] end), body:$body[0:600]}
    + (if $concurrent then {concurrent:true} else {} end)' >> "$rec"
  echo "$STATUS ${ms}ms ${rid:--} $METHOD $PATH_"
  printf '%s\n' "${body:0:600}"
}

call_with_retry() {
  local rec=$1 concurrent=$2
  attempt "$rec" "$concurrent"
  if [[ $STATUS -eq 429 ]]; then
    local wait=${RETRY_AFTER:-15}
    [[ "$wait" =~ ^[0-9]+$ ]] || wait=15
    (( wait > 60 )) && wait=60
    sleep "$wait"
    attempt "$rec" "$concurrent"
  fi
}

parse_request() {
  [[ $# -ge 3 ]] || { echo "api.sh: $SUB needs <role|-> <METHOD> <path>" >&2; usage; exit 1; }
  ROLE=$1 METHOD=${2^^} PATH_=$3
  shift 3
  BODY="" EXTRA=()
  if [[ $# -gt 0 && "$1" != "--" ]]; then BODY=$1; shift; fi
  if [[ $# -gt 0 ]]; then
    [[ "$1" == "--" ]] || die "unexpected argument: $1"
    shift
    EXTRA=("$@")
  fi
}

summary() {
  need_env E2E_OUT
  [[ -f "$E2E_OUT" ]] || die "no records yet: $E2E_OUT"
  jq -rs --argjson slow "${E2E_SLOW_MS:-1000}" '
    (group_by(.status) | .[] | "\(.[0].status)\t\(length)"),
    "",
    "failures (status 0 or >= 500):",
    (.[] | select(.status == 0 or .status >= 500) | "\(.ts) \(.status) \(.method) \(.path) \(.request_id)"),
    "",
    "slow (>= \($slow)ms, slowest first):",
    ([.[] | select(.ms >= $slow)] | sort_by(-.ms) | .[] | "\(.ms)ms \(.status) \(.method) \(.path) \(.request_id)")
  ' "$E2E_OUT"
}

[[ $# -ge 1 ]] || { usage; exit 1; }
SUB=$1; shift
FAILED=0
case "$SUB" in
  call|twice)
    need_env E2E_BASE E2E_OUT
    parse_request "$@"
    [[ "$ROLE" == "-" ]] || need_env E2E_TOKENS
    WORK=$(mktemp -d)
    trap 'rm -rf "$WORK"' EXIT
    load_auth
    if [[ "$SUB" == call ]]; then
      call_with_retry "$E2E_OUT" false
    else
      for n in 1 2; do
        ( call_with_retry "$WORK/rec.$n" true > "$WORK/out.$n" ) &
      done
      wait
      for n in 1 2; do
        echo "[$n]"
        cat "$WORK/out.$n"
        cat "$WORK/rec.$n" >> "$E2E_OUT"
      done
      if jq -e -s 'any(.[]; .status == 0)' "$WORK/rec.1" "$WORK/rec.2" >/dev/null; then FAILED=1; fi
    fi
    exit "$FAILED"
    ;;
  summary) summary ;;
  *) echo "api.sh: unknown subcommand: $SUB" >&2; usage; exit 1 ;;
esac
