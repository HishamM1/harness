#!/usr/bin/env bash
set -euo pipefail

SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=10)
ERR_RE='(error|critical|alert|emergency|exception|traceback|panic|fatal|failed|warn|" 5[0-9][0-9] |status[=:] ?5[0-9][0-9])'
shopt -s nullglob

usage() {
  cat >&2 <<'USAGE'
usage:
  logs.sh mark <sources.tsv>
  logs.sh new <baseline.tsv> [--errors] [--max N]

sources.tsv lines: name<TAB>kind<TAB>target
  file  target is a path or glob
  ssh   target is host:/path-or-glob
  cmd   target is a shell command containing {since}
USAGE
  exit 64
}

die() {
  echo "logs.sh: $*" >&2
  exit 1
}

need() {
  command -v "$1" >/dev/null 2>&1 || die "missing tool: $1"
}

now_utc() {
  date -u +%Y-%m-%dT%H:%M:%SZ
}

expand() {
  local kind=$1 target=$2 host path f
  case "$kind" in
    file)
      local IFS=
      local files=($target)
      for f in "${files[@]}"; do
        if [ -f "$f" ]; then
          printf '%s\t%s\n' "$f" "$(stat -c %s "$f")"
        fi
      done
      ;;
    ssh)
      host=${target%%:*}
      path=${target#*:}
      ssh -n "${SSH_OPTS[@]}" "$host" "for f in $path; do if [ -f \"\$f\" ]; then printf '%s\t%s\n' \"\$f\" \"\$(stat -c %s \"\$f\")\"; fi; done"
      ;;
  esac
}

read_from() {
  local kind=$1 target=$2 file=$3 offset=$4 host
  case "$kind" in
    file) tail -c +$((offset + 1)) "$file" ;;
    ssh)
      host=${target%%:*}
      ssh -n "${SSH_OPTS[@]}" "$host" "tail -c +$((offset + 1)) '$file'"
      ;;
  esac
}

sources() {
  awk -F'\t' 'NF >= 3 && $1 !~ /^#/ && !seen[$1 FS $2 FS $3]++ {print $1 FS $2 FS $3}' "$1"
}

cmd_mark() {
  local file=${1:-}
  [ -n "$file" ] || usage
  [ -r "$file" ] || die "cannot read sources file: $file"
  local start name kind target rows f size
  start=$(now_utc)
  printf '#start\t%s\n' "$start"
  while IFS=$'\t' read -r name kind target; do
    case "$kind" in
      file | ssh)
        rows=$(expand "$kind" "$target") || die "$name: cannot list $target"
        if [ -z "$rows" ]; then
          printf '%s\t%s\t%s\t\t0\n' "$name" "$kind" "$target"
        else
          while IFS=$'\t' read -r f size; do
            printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$kind" "$target" "$f" "$size"
          done <<<"$rows"
        fi
        ;;
      cmd) printf '%s\tcmd\t%s\t\t%s\n' "$name" "$target" "$start" ;;
      *) die "unknown kind '$kind' for source $name" ;;
    esac
  done < <(sources "$file")
}

FAILED=0

emit() {
  local name=$1 label=$2 out=$3 errors=$4 max=$5 total rc=0
  if [ "$errors" = 1 ]; then
    out=$(printf '%s\n' "$out" | grep -Ei "$ERR_RE") || rc=$?
    if [ "$rc" -gt 1 ]; then
      echo "!! $name: grep failed" >&2
      FAILED=1
      return
    fi
  fi
  [ -n "$out" ] || return 0
  total=$(printf '%s\n' "$out" | wc -l)
  printf '== %s %s\n' "$name" "$label"
  printf '%s\n' "$out" | sed -n "1,${max}p"
  if [ "$total" -gt "$max" ]; then
    printf -- '-- truncated: %s lines, showing first %s; give the rest to log-triager\n' "$total" "$max"
  fi
}

cmd_new() {
  local baseline=${1:-}
  [ -n "$baseline" ] || usage
  shift
  local errors=0 max=400
  while [ $# -gt 0 ]; do
    case "$1" in
      --errors) errors=1 ;;
      --max)
        [ $# -ge 2 ] || usage
        max=$2
        shift
        ;;
      *) usage ;;
    esac
    shift
  done
  [[ "$max" =~ ^[0-9]+$ ]] && [ "$max" -gt 0 ] || die "--max needs a positive integer"
  [ -r "$baseline" ] || die "cannot read baseline: $baseline"

  local -A offsets=() since=()
  local name kind target f off k
  while IFS=$'\037' read -r name kind target f off; do
    case "$name" in '#start' | '') continue ;; esac
    k="$name"$'\t'"$kind"$'\t'"$target"
    if [ "$kind" = cmd ]; then
      since[$k]=$off
    elif [ -n "$f" ]; then
      offsets[$k$'\t'$f]=$off
    fi
  done < <(awk -F'\t' -v OFS='\037' '{$1 = $1; print}' "$baseline")

  local rows size o out cmd
  while IFS=$'\t' read -r name kind target; do
    k="$name"$'\t'"$kind"$'\t'"$target"
    case "$kind" in
      cmd)
        cmd=${target//\{since\}/${since[$k]:-}}
        if out=$(bash -c "$cmd" 2>&1); then
          emit "$name" cmd "$out" "$errors" "$max"
        else
          echo "!! $name: $out" >&2
          FAILED=1
        fi
        ;;
      file | ssh)
        if ! rows=$(expand "$kind" "$target" 2>&1); then
          echo "!! $name: $rows" >&2
          FAILED=1
          continue
        fi
        while IFS=$'\t' read -r f size; do
          [ -n "$f" ] || continue
          o=${offsets[$k$'\t'$f]:-0}
          if [ "$size" -lt "$o" ]; then o=0; fi
          if out=$(read_from "$kind" "$target" "$f" "$o" 2>&1); then
            emit "$name" "$f" "$out" "$errors" "$max"
          else
            echo "!! $name: $out" >&2
            FAILED=1
          fi
        done <<<"$rows"
        ;;
      *) die "unknown kind '$kind' for source $name" ;;
    esac
  done < <(sources "$baseline")

  if [ "$FAILED" = 1 ]; then
    exit 2
  fi
}

need awk
need tail
need sed
[ $# -ge 1 ] || usage
sub=$1
shift
case "$sub" in
  mark) cmd_mark "$@" ;;
  new) cmd_new "$@" ;;
  *) usage ;;
esac
