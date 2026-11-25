#!/usr/bin/env bash
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
API="$HERE/api.sh"
UI="$HERE/ui.mjs"
T=$(mktemp -d)
SERVER_PID=""
cleanup() {
  [[ -n "$SERVER_PID" ]] && kill "$SERVER_PID" 2>/dev/null || true
  rm -rf "$T"
}
trap cleanup EXIT

ok() { echo "ok $*"; }
fail() { echo "FAIL $*" >&2; exit 1; }
assert_eq() { [[ "$1" == "$2" ]] || fail "$3: expected '$2' got '$1'"; ok "$3"; }
assert_contains() { [[ "$1" == *"$2"* ]] || fail "$3: '$2' not in '$1'"; ok "$3"; }

cat > "$T/server.mjs" <<'JS'
import http from 'node:http';
let limited = 0;
const server = http.createServer((req, res) => {
  let body = '';
  req.on('data', (c) => (body += c));
  req.on('end', () => {
    const json = (status, obj, headers = {}) => {
      res.writeHead(status, { 'Content-Type': 'application/json', ...headers });
      res.end(JSON.stringify(obj));
    };
    const url = new URL(req.url, 'http://x');
    if (req.method === 'GET' && url.pathname === '/ok') return json(200, { ok: true }, { 'X-Request-Id': 'abc123' });
    if (req.method === 'POST' && url.pathname === '/echo') return json(201, { body, auth: Boolean(req.headers.authorization) });
    if (url.pathname === '/limited') {
      if (limited++ === 0) return json(429, { error: 'slow down' }, { 'Retry-After': '1' });
      return json(200, { ok: true });
    }
    if (url.pathname === '/boom') return json(500, { error: 'boom' });
    if (url.pathname === '/slow') return setTimeout(() => json(200, { ok: true }), 300);
    if (url.pathname === '/unnamed') {
      res.writeHead(200, { 'Content-Type': 'text/html' });
      return res.end('<html lang="en"><head><title>t</title></head><body><main><h1>Hello</h1><button></button></main></body></html>');
    }
    if (url.pathname === '/page') {
      res.writeHead(200, { 'Content-Type': 'text/html' });
      return res.end('<html lang="en"><body><h1>Hello</h1></body></html>');
    }
    json(404, { error: 'not found' });
  });
});
server.listen(0, '127.0.0.1', () => console.log(server.address().port));
JS

node "$T/server.mjs" > "$T/port" &
SERVER_PID=$!
for _ in $(seq 50); do [[ -s "$T/port" ]] && break; sleep 0.1; done
PORT=$(cat "$T/port")
[[ -n "$PORT" ]] || fail "server did not start"

export E2E_BASE="http://127.0.0.1:$PORT"
export E2E_TOKENS="$T/tokens"
export E2E_OUT="$T/out.jsonl"
SECRET="s3cr3t-token-value"
printf 'admin=%s\n' "$SECRET" > "$T/tokens"

out=$("$API" call admin GET /ok)
first=$(head -n 1 <<<"$out")
[[ "$first" =~ ^200\ [0-9]+ms\ abc123\ GET\ /ok$ ]] || fail "first line format: $first"
ok "call first line format"

out2=$("$API" call admin POST /echo '{"a":1}')
assert_contains "$out2" '"auth":true' "authorization header sent"
assert_contains "$(head -n 1 <<<"$out2")" "201" "echo status"

out3=$("$API" call - POST /echo '{"a":1}')
assert_contains "$out3" '"auth":false' "no auth header for role -"

"$API" call - GET /boom > /dev/null
"$API" call - GET /limited > "$T/limited.out"
assert_eq "$(jq -s '[.[] | select(.path == "/limited")] | length' "$E2E_OUT")" 2 "429 retry produced two records"
assert_eq "$(jq -s '[.[] | select(.path == "/limited")] | map(.status) | join(",")' -r "$E2E_OUT")" "429,200" "429 then 200"

"$API" twice admin GET /ok > "$T/twice.out"
assert_contains "$(cat "$T/twice.out")" "[1]" "twice label 1"
assert_contains "$(cat "$T/twice.out")" "[2]" "twice label 2"
assert_eq "$(jq -s '[.[] | select(.concurrent == true)] | length' "$E2E_OUT")" 2 "twice produced two concurrent records"

while IFS= read -r line; do jq -e . <<<"$line" > /dev/null || fail "invalid JSON line"; done < "$E2E_OUT"
ok "every record is valid JSON"
jq -e -s 'all(.[]; has("ts") and has("role") and has("method") and has("path") and (.status | type == "number") and has("ms") and has("request_id") and has("request_body") and has("body"))' "$E2E_OUT" > /dev/null || fail "record fields"
ok "records have expected fields"
assert_eq "$(jq -s -r '[.[] | select(.path == "/echo" and .role == "admin")][0].request_body' "$E2E_OUT")" '{"a":1}' "request_body recorded"

grep -q "$SECRET" "$E2E_OUT" && fail "token in output file"
[[ "$out$out2$out3" == *"$SECRET"* ]] && fail "token in stdout"
ok "no token in file or stdout"

"$API" call - GET /slow > /dev/null
sum=$(E2E_SLOW_MS=200 "$API" summary)
assert_contains "${sum#*slow (}" "/slow" "summary lists the slow call"
[[ "${sum#*slow (}" == *"/ok"* ]] && fail "fast call listed as slow"
ok "fast call not listed as slow"
assert_contains "$sum" "/boom" "summary lists /boom"
assert_contains "$sum" "500" "summary counts 500"

if "$API" call nobody GET /ok 2>/dev/null; then fail "unknown role should fail"; fi
ok "unknown role exits non-zero"
if env -u E2E_BASE "$API" call - GET /ok 2>/dev/null; then fail "missing E2E_BASE should fail"; fi
ok "missing E2E_BASE exits non-zero"
if "$API" bogus 2>/dev/null; then fail "unknown subcommand should fail"; fi
ok "unknown subcommand exits non-zero"
dead=$(E2E_BASE="http://127.0.0.1:1" "$API" call - GET /ok 2>/dev/null) && fail "transport failure should exit non-zero"
ok "transport failure exits non-zero"
assert_eq "$(jq -s '[.[] | select(.status == 0)] | length' "$E2E_OUT")" 1 "transport failure recorded with status 0"

node --check "$UI"
ok "ui.mjs node --check"

node --input-type=module -e "
import { localize } from '$UI';
import assert from 'node:assert';
assert.equal(localize('http://h/a/b', 'ar', 'path'), 'http://h/ar/a/b');
assert.equal(localize('http://h/a', 'ar', 'query:lang'), 'http://h/a?lang=ar');
assert.equal(localize('http://h/a', 'ar', 'browser'), 'http://h/a');
"
ok "localize path, query and browser"

if env -u E2E_PW_FROM E2E_DIR="$T" node "$UI" sweep --area t --base "$E2E_BASE" --paths /page 2> "$T/err"; then fail "sweep without E2E_PW_FROM should fail"; fi
assert_contains "$(cat "$T/err")" "E2E_PW_FROM" "sweep without E2E_PW_FROM errors"

if E2E_PW_FROM="$T" E2E_DIR="$T" node "$UI" sweep --area t --base "$E2E_BASE" --paths /page --browser opera 2> "$T/err"; then fail "unknown browser should fail"; fi
assert_contains "$(cat "$T/err")" "unknown browser opera" "unknown browser errors"
if E2E_PW_FROM="$T" E2E_DIR="$T" node "$UI" sweep --area t --base "$E2E_BASE" --paths /page --a11y maybe 2> "$T/err"; then fail "bad --a11y should fail"; fi
assert_contains "$(cat "$T/err")" "bad --a11y" "bad --a11y errors"

if [[ -n "${E2E_PW_FROM:-}" ]] && E2E_DIR="$T" node "$UI" sweep --area t --base "$E2E_BASE" --paths /page --widths 390 > "$T/sweep.out" 2> "$T/sweep.err"; then
  jq -e '.verdict == "pass"' "$T/sweep.out" > /dev/null || fail "sweep verdict: $(cat "$T/sweep.out")"
  png=$(jq -r '.screenshot' "$T/sweep.out")
  [[ -s "$png" && "$(head -c 4 "$png" | tail -c 3)" == "PNG" ]] || fail "screenshot not a PNG: $png"
  ok "sweep wrote a PNG and a JSON line"
  jq -e '(.loadMs | type == "number") and (.slowRequests | type == "array") and .browser == "chromium"' "$T/sweep.out" > /dev/null || fail "sweep timing fields: $(cat "$T/sweep.out")"
  ok "sweep records load time, slow requests and browser"
  jq -e 'has("trace") | not' "$T/sweep.out" > /dev/null || fail "passing sweep line kept a trace"
  [[ ! -e "$T/traces" || -z "$(ls "$T/traces")" ]] || fail "passing sweep left a trace file"
  ok "passing sweep keeps no trace"
  E2E_DIR="$T" node "$UI" sweep --area t --base "$E2E_BASE" --paths /missing-page --widths 390 > "$T/trace.out" 2> "$T/trace.err" || true
  zip=$(jq -r '.trace' "$T/trace.out")
  [[ "$(jq -r '.verdict' "$T/trace.out")" == "fail" && -s "$zip" && "$(head -c 2 "$zip")" == "PK" ]] || fail "failed sweep trace: $(cat "$T/trace.out" "$T/trace.err")"
  ok "failed sweep keeps a trace zip"
  E2E_DIR="$T" node "$UI" sweep --area t --base "$E2E_BASE" --paths /unnamed --widths 390 --a11y on --timezone Asia/Tokyo > "$T/a11y.out" 2> "$T/a11y.err" || true
  if [[ -s "$T/a11y.out" ]] && jq -e 'has("a11y")' "$T/a11y.out" > /dev/null; then
    jq -e '.verdict == "fail" and any(.a11y[]; .id == "button-name")' "$T/a11y.out" > /dev/null || fail "a11y sweep: $(cat "$T/a11y.out")"
    ok "a11y sweep fails a button with no name"
  else
    assert_contains "$(cat "$T/a11y.out" "$T/a11y.err")" "axe-core" "a11y without axe-core says so"
  fi
else
  echo "skip: playwright not available"
fi
