HOOKS_DIR=$(dirname "${BASH_SOURCE[0]}")

jqr() { jq "$@" | tr -d '\r'; }

segments() { perl "$HOOKS_DIR/segments.pl" "$1" <<<"$2"; }

deny() {
  jq -n --arg r "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
  exit 0
}

context() {
  jq -n --arg e "$1" --arg c "$2" '{hookSpecificOutput: {hookEventName: $e, additionalContext: $c}}'
  exit 0
}

to_unix() {
  case "$1" in
    [A-Za-z]:*) cygpath -u "$1" 2>/dev/null ;;
    *) printf '%s\n' "${1//\\//}" ;;
  esac
}

resolve() {
  local p
  p=$(to_unix "$2")
  case "$p" in /*) printf '%s\n' "$p" ;; *) printf '%s\n' "$1/$p" ;; esac
}

tool_name() { local n=${1##*[/\\]}; n=${n%.cmd}; n=${n%.ps1}; n=${n%.exe}; printf '%s\n' "$n"; }

git_parse() {
  gdir=$1; shift; shift
  while [ $# -gt 0 ]; do
    case "$1" in
      -C) gdir=$(resolve "$gdir" "$2"); shift 2 ;;
      -c|--git-dir|--work-tree|--namespace) shift 2 ;;
      -*) shift ;;
      *) break ;;
    esac
  done
  gsub=${1:-}
  [ $# -gt 0 ] && shift
  gargs=("$@")
}
