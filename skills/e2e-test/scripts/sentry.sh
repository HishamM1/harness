#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'USAGE'
usage:
  sentry.sh open <org> <project> [environment]
  sentry.sh new <org> <project> <since-iso-utc> [environment] [baseline.tsv]
  sentry.sh events <org> <issue-id> <since-iso-utc>

env: SENTRY_AUTH_TOKEN (required), SENTRY_URL (default https://sentry.io)
USAGE
  exit 64
}

die() {
  echo "sentry.sh: $*" >&2
  exit 1
}

[[ $# -gt 0 ]] || usage

for t in curl jq; do
  command -v "$t" >/dev/null 2>&1 || die "missing tool: $t"
done
: "${SENTRY_AUTH_TOKEN:?sentry.sh: SENTRY_AUTH_TOKEN is not set}"
BASE=${SENTRY_URL:-https://sentry.io}
BASE=${BASE%/}
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

qs() {
  jq -rn '[$ARGS.positional | _nwise(2) | "\(.[0])=\(.[1] | @uri)"] | join("&")' --args "$@"
}

check_since() {
  [[ "$1" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]] || die "since must look like 2026-11-20T13:05:09Z, got: $1"
}

fetch() {
  local url=$1 status
  status=$(printf 'header = "Authorization: Bearer %s"\n' "$SENTRY_AUTH_TOKEN" |
    curl -sS -X GET -K - -D "$TMP/headers" -o "$TMP/body" -w '%{http_code}' "$url") || die "request failed: $url"
  if [[ ! "$status" =~ ^2 ]]; then
    echo "HTTP $status: $(jq -r '.detail // empty' "$TMP/body" 2>/dev/null)" >&2
    exit 1
  fi
}

pages() {
  local url=$1 i
  for i in 1 2 3 4 5; do
    fetch "$url"
    cat "$TMP/body"
    url=$(tr -d '\r' <"$TMP/headers" | grep -i '^link:' | tr ',' '\n' |
      grep 'rel="next"' | grep 'results="true"' | sed -E 's/^[^<]*<([^>]*)>.*/\1/') || break
    [ -n "$url" ] || break
  done
}

issues_url() {
  local org=$1 project=$2 env=$3 start=$4 query=$5 q
  local args=(project "$project" query "$query" limit 100 sort date)
  [ -z "$env" ] || args+=(environment "$env")
  [ -z "$start" ] || args+=(start "$start" end "$(date -u +%Y-%m-%dT%H:%M:%SZ)")
  q=$(qs "${args[@]}")
  printf '%s/api/0/organizations/%s/issues/?%s' "$BASE" "$org" "$q"
}

COLS='.shortId, .id, .level, .count, .firstSeen, .lastSeen, .title, .permalink'

cmd_open() {
  [ $# -ge 2 ] || usage
  pages "$(issues_url "$1" "$2" "${3:-}" "" "is:unresolved")" | jq -r ".[] | [$COLS] | @tsv"
}

cmd_new() {
  [ $# -ge 3 ] || usage
  local since=$3 baseline=${5:-/dev/null}
  check_since "$since"
  [ -r "$baseline" ] || die "cannot read baseline: $baseline"
  pages "$(issues_url "$1" "$2" "${4:-}" "$since" "")" |
    jq -r --arg since "$since" --rawfile base "$baseline" '
      ($base | split("\n") | map(split("\t")[1]?)) as $ids
      | .[]
      | (if .firstSeen[0:19] >= $since[0:19] then "NEW"
         elif (.id as $i | $ids | index($i)) then "EXISTING"
         else "REGRESSED" end) as $kind
      | [$kind, '"$COLS"'] | @tsv'
}

cmd_events() {
  [ $# -ge 3 ] || usage
  local since=$3 q
  check_since "$since"
  q=$(qs start "$since" end "$(date -u +%Y-%m-%dT%H:%M:%SZ)" full true)
  pages "$BASE/api/0/organizations/$1/issues/$2/events/?$q" |
    jq -r --arg since "$since" '
      def tag($k): first(.tags[]? | select(.key == $k) | .value) // "";
      .[]
      | select(.dateCreated[0:19] >= $since[0:19])
      | [.eventID, .dateCreated,
         (first(.tags[]? | select(.key | IN("request_id", "request-id", "x-request-id", "requestId")) | .value) // ""),
         tag("url"),
         (.transaction // tag("transaction")),
         .title] | @tsv'
}

[ $# -ge 1 ] || usage
sub=$1
shift
case "$sub" in
  open) cmd_open "$@" ;;
  new) cmd_new "$@" ;;
  events) cmd_events "$@" ;;
  *) usage ;;
esac
