#!/usr/bin/env bash
set -euo pipefail
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
APP="$HERE/evals/api-run-finds-planted-bugs/files"
T=$(mktemp -d)
PORT=$((20000 + RANDOM % 20000))
B="http://127.0.0.1:$PORT"
PASS=0
FAILED=0
ok() { PASS=$((PASS + 1)); echo "ok   $1"; }
fail() { FAILED=$((FAILED + 1)); echo "FAIL $1"; }
eq() { if [ "$2" = "$3" ]; then ok "$1"; else fail "$1: got '$2', expected '$3'"; fi; }

PORT=$PORT DATA_FILE="$T/data.json" LOG_FILE="$T/app.log" node "$APP/server.js" &
PID=$!
trap 'kill $PID 2>/dev/null; rm -rf "$T"' EXIT
for _ in $(seq 50); do curl -fs "$B/health" >/dev/null 2>&1 && break; sleep 0.1; done

token() { curl -s "$B/api/login" -d "{\"email\":\"$1\",\"password\":\"$2\"}" | sed 's/.*"token":"\([a-f0-9]*\)".*/\1/'; }
code() { curl -s -o /dev/null -w '%{http_code}' "$@"; }
MEMBER=$(token member@notes.test member-pass-1)

eq "login returns a token" "${#MEMBER}" 48
eq "no token is 401" "$(code "$B/api/notes")" 401
eq "empty title is 422" "$(code -H "Authorization: Bearer $MEMBER" "$B/api/notes" -d '{"title":" "}')" 422
eq "missing title is 500" "$(code -H "Authorization: Bearer $MEMBER" "$B/api/notes" -d '{}')" 500
eq "the 500 is logged with a server.js frame" "$(grep -c 'ERROR .* POST /api/notes TypeError' "$T/app.log")$(grep -c 'server.js:78' "$T/app.log")" 11
eq "member reads another member's note" "$(code -H "Authorization: Bearer $MEMBER" "$B/api/notes/3")" 200
eq "member cannot delete another member's note" "$(code -X DELETE -H "Authorization: Bearer $MEMBER" "$B/api/notes/3")" 403
eq "edit answers 200 with the new title" "$(curl -s -X PATCH -H "Authorization: Bearer $MEMBER" "$B/api/notes/2" -d '{"title":"Changed"}')" '{"data":{"id":2,"ownerId":2,"title":"Changed","body":"Milk, bread."}}'
eq "edit is not saved" "$(curl -s -H "Authorization: Bearer $MEMBER" "$B/api/notes/2")" '{"data":{"id":2,"ownerId":2,"title":"Groceries","body":"Milk, bread."}}'
eq "both notes-app fixtures are identical" "$(diff -r "$APP" "$HERE/evals/plans-and-baselines-before-testing/files" && echo same)" same

for y in "$HERE"/evals/*/case.yaml; do
  c=$(dirname "$y")
  n=$(basename "$c")
  eq "$n: case.yaml names the folder" "$(sed -n 's/^name: //p' "$c/case.yaml")" "$n"
  eq "$n: every grader has the header" "$(grep -L '^focus: trace$' "$c"/graders/*.md | wc -l)" 0
  S=$(mktemp -d -p "$T")
  (cd "$S" && bash "$c/place-files.sh")
  for f in $(sed -n 's/^Input files: //p' "$c/prompt.md" | tr -d ','); do
    [ -e "$S/$f" ] || fail "$n: input file $f missing after place-files.sh"
  done
  ok "$n: place-files.sh ran"
done
eq "notes-app scaffold is a git repo on main" "$(cd "$T" && d=$(mktemp -d -p .) && cd "$d" && bash "$HERE/evals/api-run-finds-planted-bugs/place-files.sh" && git rev-parse --abbrev-ref HEAD)" main

echo "$PASS passed, $FAILED failed"
[ "$FAILED" -eq 0 ]
