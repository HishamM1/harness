import fs from 'node:fs';
import path from 'node:path';

const ELEMENT_KEY = 'element-6066-11e4-a52e-4f735466cecf';

const clean = (s) => String(s).toLowerCase().replace(/[^a-z0-9-]+/g, '-').replace(/^-+|-+$/g, '') || 'x';

function shotsDir() {
  if (process.env.E2E_SHOTS) return process.env.E2E_SHOTS;
  if (!process.env.E2E_DIR) throw new Error('missing env var E2E_DIR');
  return path.join(process.env.E2E_DIR, 'screenshots');
}

const installCollector = () => {
  if (window.__e2eErrors) return;
  window.__e2eErrors = [];
  window.addEventListener('error', (e) => window.__e2eErrors.push(`error: ${e.message}`));
  window.addEventListener('unhandledrejection', (e) =>
    window.__e2eErrors.push(`unhandledrejection: ${e.reason && e.reason.message ? e.reason.message : e.reason}`),
  );
  const original = console.error;
  console.error = (...a) => {
    window.__e2eErrors.push(`console.error: ${a.map(String).join(' ')}`);
    original.apply(console, a);
  };
};

export async function launchTauri({
  binary,
  driverUrl = process.env.E2E_TAURI_DRIVER || 'http://127.0.0.1:4444',
  args = [],
} = {}) {
  if (!binary) throw new Error('launchTauri needs binary');
  const base = driverUrl.replace(/\/+$/, '');

  async function request(method, endpoint, body) {
    const response = await fetch(`${base}${endpoint}`, {
      method,
      headers: { 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    const text = await response.text();
    let json;
    try {
      json = JSON.parse(text);
    } catch (error) {
      throw new Error(`${method} ${endpoint}: HTTP ${response.status} non-JSON response: ${text.slice(0, 200)}`, {
        cause: error,
      });
    }
    const value = json.value;
    if (value && typeof value === 'object' && value.error) {
      throw new Error(`${method} ${endpoint}: ${value.error}: ${value.message}`);
    }
    if (!response.ok) throw new Error(`${method} ${endpoint}: HTTP ${response.status}`);
    return value;
  }

  const created = await request('POST', '/session', {
    capabilities: { alwaysMatch: { 'tauri:options': { application: binary, args }, browserName: 'wry' } },
  });
  const session = `/session/${created.sessionId}`;

  const api = {
    async find(css) {
      try {
        const el = await request('POST', `${session}/element`, { using: 'css selector', value: css });
        return el[ELEMENT_KEY];
      } catch (error) {
        throw new Error(`element not found for selector ${css}: ${error.message}`, { cause: error });
      }
    },
    async click(css) {
      const id = await api.find(css);
      await request('POST', `${session}/element/${id}/click`, {});
    },
    async type(css, text) {
      const id = await api.find(css);
      await request('POST', `${session}/element/${id}/value`, { text });
    },
    async text(css) {
      const id = await api.find(css);
      return request('GET', `${session}/element/${id}/text`);
    },
    async exists(css) {
      const els = await request('POST', `${session}/elements`, { using: 'css selector', value: css });
      return els.length > 0;
    },
    async waitFor(css, ms = 10000) {
      const deadline = Date.now() + ms;
      while (!(await api.exists(css))) {
        if (Date.now() > deadline) throw new Error(`timeout after ${ms}ms waiting for selector ${css}`);
        await new Promise((r) => setTimeout(r, 100));
      }
    },
    exec(script, args = []) {
      return request('POST', `${session}/execute/sync`, { script, args });
    },
    collect() {
      return api.exec(`(${installCollector.toString()})()`);
    },
    errors() {
      return api.exec('return window.__e2eErrors || []');
    },
    size(width, height) {
      return request('POST', `${session}/window/rect`, { width, height });
    },
    async shot({ area, slug, width, locale }) {
      const png = await request('GET', `${session}/screenshot`);
      const dir = shotsDir();
      fs.mkdirSync(dir, { recursive: true });
      const full = path.join(dir, `${clean(area)}-${clean(slug)}-${width}-${locale}.png`);
      fs.writeFileSync(full, Buffer.from(png, 'base64'));
      return { full };
    },
    quit() {
      return request('DELETE', session);
    },
  };
  return api;
}
