#!/usr/bin/env bash
set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
UI="$HERE/ui.mjs"
TAURI="$HERE/tauri.mjs"
T=$(mktemp -d)
SERVER_PID=""
cleanup() {
  [[ -n "$SERVER_PID" ]] && kill "$SERVER_PID" 2>/dev/null || true
  rm -rf "$T"
}
trap cleanup EXIT

ok() { echo "ok $*"; }
fail() { echo "FAIL $*" >&2; exit 1; }

node --check "$TAURI"
ok "tauri.mjs node --check"

cat > "$T/driver.mjs" <<'JS'
import http from 'node:http';
const PNG = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';
const ELEMENT = 'element-6066-11e4-a52e-4f735466cecf';
const calls = [];
const server = http.createServer((req, res) => {
  let body = '';
  req.on('data', (c) => (body += c));
  req.on('end', () => {
    const send = (status, value) => {
      res.writeHead(status, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ value }));
    };
    const url = new URL(req.url, 'http://x');
    const parsed = body ? JSON.parse(body) : null;
    if (url.pathname === '/_calls') {
      res.writeHead(200, { 'Content-Type': 'application/json' });
      return res.end(JSON.stringify(calls));
    }
    calls.push({ method: req.method, path: url.pathname, body: parsed });
    const p = url.pathname;
    if (req.method === 'POST' && p === '/session') return send(200, { sessionId: 's1', capabilities: {} });
    if (req.method === 'POST' && p === '/session/s1/element') {
      if (parsed.value === '#missing') return send(404, { error: 'no such element', message: 'nothing matches', stacktrace: '' });
      return send(200, { [ELEMENT]: 'e1' });
    }
    if (req.method === 'POST' && p === '/session/s1/elements') return send(200, parsed.value === '#missing' ? [] : [{ [ELEMENT]: 'e1' }]);
    if (req.method === 'POST' && p === '/session/s1/element/e1/click') return send(200, null);
    if (req.method === 'POST' && p === '/session/s1/element/e1/value') return send(200, null);
    if (req.method === 'GET' && p === '/session/s1/element/e1/text') return send(200, 'Hello');
    if (req.method === 'POST' && p === '/session/s1/execute/sync') return send(200, parsed.script.includes('__e2eErrors ||') ? ['boom'] : null);
    if (req.method === 'POST' && p === '/session/s1/window/rect') return send(200, parsed);
    if (req.method === 'GET' && p === '/session/s1/screenshot') return send(200, PNG);
    if (req.method === 'DELETE' && p === '/session/s1') return send(200, null);
    send(404, { error: 'unknown command', message: `${req.method} ${p}`, stacktrace: '' });
  });
});
server.listen(0, '127.0.0.1', () => console.log(server.address().port));
JS

node "$T/driver.mjs" > "$T/port" &
SERVER_PID=$!
for _ in $(seq 50); do [[ -s "$T/port" ]] && break; sleep 0.1; done
PORT=$(cat "$T/port")
[[ -n "$PORT" ]] || fail "mock driver did not start"

cat > "$T/tauri-test.mjs" <<JS
import assert from 'node:assert';
import fs from 'node:fs';
import { launchTauri } from '$TAURI';

const driverUrl = 'http://127.0.0.1:$PORT';
const callsOf = async () => (await fetch(driverUrl + '/_calls')).json();
const last = async () => (await callsOf()).at(-1);

const app = await launchTauri({ binary: '/path/to/app', driverUrl, args: ['--x'] });
const [first] = await callsOf();
assert.equal(first.path, '/session');
assert.deepEqual(first.body.capabilities.alwaysMatch['tauri:options'], { application: '/path/to/app', args: ['--x'] });
assert.equal(first.body.capabilities.alwaysMatch.browserName, 'wry');

assert.equal(await app.find('h1'), 'e1');
assert.deepEqual(await last(), { method: 'POST', path: '/session/s1/element', body: { using: 'css selector', value: 'h1' } });

await app.click('#go');
assert.deepEqual(await last(), { method: 'POST', path: '/session/s1/element/e1/click', body: {} });

await app.type('#name', 'abc');
assert.deepEqual(await last(), { method: 'POST', path: '/session/s1/element/e1/value', body: { text: 'abc' } });

assert.equal(await app.text('h1'), 'Hello');
assert.equal(await app.exists('h1'), true);
assert.equal(await app.exists('#missing'), false);
await app.waitFor('h1', 500);
await assert.rejects(() => app.waitFor('#missing', 300), /#missing/);

await assert.rejects(() => app.find('#missing'), (e) => e.message.includes('#missing') && e.message.includes('no such element'));

await app.collect();
const exec = await last();
assert.equal(exec.path, '/session/s1/execute/sync');
assert.ok(exec.body.script.includes('unhandledrejection') && exec.body.script.includes('console.error') && exec.body.script.includes('__e2eErrors'));
assert.deepEqual(await app.errors(), ['boom']);

await app.size(390, 800);
assert.deepEqual(await last(), { method: 'POST', path: '/session/s1/window/rect', body: { width: 390, height: 800 } });

const { full } = await app.shot({ area: 'My Area', slug: 'Home', width: 390, locale: 'en' });
assert.equal(full.split('/').at(-1), 'my-area-home-390-en.png');
assert.ok(fs.statSync(full).size > 0);
assert.equal(fs.readFileSync(full).subarray(1, 4).toString(), 'PNG');

await app.quit();
assert.deepEqual(await last(), { method: 'DELETE', path: '/session/s1', body: null });

await assert.rejects(() => launchTauri({ binary: '/x', driverUrl: driverUrl + '/nope' }), /unknown command/);
JS

E2E_SHOTS="$T/shots" node "$T/tauri-test.mjs" || fail "tauri client against mock driver"
ok "tauri client: session, find, click, type, text, missing element, exec, collect, size, shot, quit"

if [[ -z "${E2E_ELECTRON_FROM:-}" ]]; then
  echo "skip electron: E2E_ELECTRON_FROM not set"
  exit 0
fi

mkdir -p "$T/app"
cat > "$T/app/main.js" <<'JS'
const { app, BrowserWindow } = require('electron');
const path = require('node:path');
app.whenReady().then(() => {
  const win = new BrowserWindow({ width: 800, height: 600 });
  win.loadFile(path.join(__dirname, 'index.html'));
});
app.on('window-all-closed', () => app.quit());
JS
cat > "$T/app/index.html" <<'HTML'
<!doctype html>
<html lang="en"><body>
<h1>Desktop Hello</h1>
<button id="open" onclick="document.querySelector('dialog').showModal()">Open</button>
<dialog><p>Inside</p></dialog>
<script>setTimeout(() => console.error('boom from app'), 200)</script>
</body></html>
HTML

cat > "$T/electron-test.mjs" <<JS
import assert from 'node:assert';
import fs from 'node:fs';
import { launchElectron, collect, shot, dialogFocus } from '$UI';

const { app, page } = await launchElectron({ main: '$T/app/main.js', cwd: process.env.E2E_ELECTRON_FROM });
try {
  const collector = collect(page);
  await page.waitForSelector('h1');
  assert.equal(await page.textContent('h1'), 'Desktop Hello');
  await page.waitForTimeout(600);
  const read = await collector.read();
  assert.ok(read.consoleErrors.includes('boom from app'), JSON.stringify(read.consoleErrors));
  const { full } = await shot(page, { area: 'desk', slug: 'home', width: 800, locale: 'en' });
  assert.ok(fs.statSync(full).size > 0);
  assert.equal(fs.readFileSync(full).subarray(1, 4).toString(), 'PNG');
  await page.click('#open');
  const focus = await dialogFocus(page, page.locator('dialog'));
  assert.equal(focus.focusInside, true);
} finally {
  await app.close();
}
JS

E2E_DIR="$T" node "$T/electron-test.mjs" || fail "electron via launchElectron"
ok "electron: heading, collect, shot, dialogFocus, close"
