#!/usr/bin/env bash
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT

ok() { echo "ok $*"; }
fail() {
  echo "FAIL $*" >&2
  exit 1
}
eq() {
  [ "$2" = "$3" ] || fail "$1: expected [$3] got [$2]"
  ok "$1"
}

mkdir "$T/logs"
printf 'a1\na2\n' >"$T/logs/a.log"
printf 'b1\n' >"$T/logs/b.log"
printf 'logs\tfile\t%s/logs/*.log\nnow\tcmd\techo since={since}\n' "$T" >"$T/sources.tsv"

"$HERE/logs.sh" mark "$T/sources.tsv" >"$T/base.tsv"
eq "mark first line is #start" "$(head -n1 "$T/base.tsv" | cut -f1)" "#start"
eq "mark rows for two files" "$(grep -c "^logs	file" "$T/base.tsv")" "2"
eq "mark records offset" "$(grep -F "/logs/a.log" "$T/base.tsv" | cut -f5)" "6"
eq "mark cmd has time" "$(grep '^now' "$T/base.tsv" | cut -f5 | grep -cE '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z$')" "1"

printf 'a3 ERROR boom\na4\n' >>"$T/logs/a.log"
printf 'c1\n' >"$T/logs/c.log"
printf 'n\n' >"$T/logs/b.log"
SINCE=$(head -n1 "$T/base.tsv" | cut -f2)

expected="== logs $T/logs/a.log
a3 ERROR boom
a4
== logs $T/logs/b.log
n
== logs $T/logs/c.log
c1
== now cmd
since=$SINCE"
eq "new prints exactly the added lines" "$("$HERE/logs.sh" new "$T/base.tsv")" "$expected"

expected="== logs $T/logs/a.log
a3 ERROR boom"
eq "new --errors filters" "$("$HERE/logs.sh" new "$T/base.tsv" --errors)" "$expected"

out=$("$HERE/logs.sh" new "$T/base.tsv" --max 1)
echo "$out" | grep -q -- '-- truncated: 2 lines, showing first 1; give the rest to log-triager' || fail "--max 1 truncation line"
ok "--max 1 prints truncation line"

printf 'logs\tfile\t%s/missing/*.log\n' "$T" >"$T/s2.tsv"
"$HERE/logs.sh" mark "$T/s2.tsv" | tail -n1 | grep -q "	0$" || fail "empty glob row"
ok "empty glob gives offset 0 row"

if "$HERE/logs.sh" bogus 2>/dev/null; then fail "unknown subcommand accepted"; fi
ok "unknown subcommand fails"

DB="$T/t.db"
sqlite3 "$DB" "CREATE TABLE users (id INTEGER PRIMARY KEY, email TEXT, pw TEXT); INSERT INTO users (email, pw) VALUES ('u@x', 'old1'), ('u@x', 'old2');"
CLIENT="sqlite3 $DB"

h=$("$HERE/otp.sh" hash bcrypt 123456)
eq "bcrypt length" "${#h}" "60"
case "$h" in *'$'*) ok "bcrypt contains \$" ;; *) fail "bcrypt has no \$" ;; esac
eq "sha1 of abc" "$("$HERE/otp.sh" hash sha1 abc)" "a9993e364706816aba3e25717850c26c9cd0d89d"

msg=$("$HERE/otp.sh" set --db "$CLIENT" --table users --column pw --where "email = 'u@x'" --algo bcrypt --value 123456 --backup "$T/bk")
eq "set message" "$msg" "set users.pw on row 2, length 60 ok"
eq "row 1 untouched" "$(sqlite3 "$DB" 'SELECT pw FROM users WHERE id=1')" "old1"
stored=$(sqlite3 "$DB" 'SELECT pw FROM users WHERE id=2')
eq "stored is bcrypt of 60 chars" "${#stored}" "60"
php -r 'exit(password_verify("123456", $argv[1]) ? 0 : 1);' "$stored" || fail "stored hash does not verify"
ok "stored hash verifies byte for byte"
eq "backup mode" "$(stat -c %a "$T/bk")" "600"
eq "backup content" "$(cat "$T/bk")" "2
old2"

if "$HERE/otp.sh" set --db "$CLIENT" --table users --column pw --where "email = 'u@x'" --algo md5 --value x --backup "$T/bk" 2>/dev/null; then
  fail "overwrote backup"
fi
ok "existing backup refused"

eq "restore message" "$("$HERE/otp.sh" restore --db "$CLIENT" --table users --column pw --backup "$T/bk")" "restored users.pw on row 2"
eq "restored old value" "$(sqlite3 "$DB" 'SELECT pw FROM users WHERE id=2')" "old2"

if "$HERE/otp.sh" set --db "$CLIENT" --table users --column pw --where "email = 'nobody'" --algo md5 --value x 2>/dev/null; then
  fail "no-match set succeeded"
fi
ok "no matching row fails"

if "$HERE/otp.sh" set --db "$CLIENT" --table 'users; DROP TABLE users' --column pw --where "1=1" --algo md5 --value x 2>/dev/null; then
  fail "bad table accepted"
fi
eq "bad table refused and table intact" "$(sqlite3 "$DB" 'SELECT count(*) FROM users')" "2"

bash -n "$HERE/sentry.sh" || fail "bash -n sentry.sh"
ok "sentry.sh syntax"
if err=$(env -u SENTRY_AUTH_TOKEN "$HERE/sentry.sh" open o p 2>&1); then fail "sentry without token succeeded"; fi
echo "$err" | grep -q SENTRY_AUTH_TOKEN || fail "sentry message missing"
ok "sentry without token fails with message"
