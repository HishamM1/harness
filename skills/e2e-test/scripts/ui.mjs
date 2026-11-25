#!/usr/bin/env node
import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const RTL = ['ar', 'he', 'fa', 'ur'];
const ENGINES = ['chromium', 'webkit', 'firefox'];
const SLOW_MS = Number(process.env.E2E_SLOW_MS || 1000);
const WCAG = ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'];

function requireEnv(name) {
  const value = process.env[name];
  if (!value) throw new Error(`missing env var ${name}`);
  return value;
}

function requireFrom() {
  return createRequire(path.join(requireEnv('E2E_PW_FROM'), 'package.json'));
}

function loadPlaywright() {
  try {
    return requireFrom()('playwright');
  } catch (error) {
    throw new Error(
      `cannot resolve playwright from ${process.env.E2E_PW_FROM} (${error.message}); install it there with the project's package manager (e.g. pnpm add -D playwright && pnpm exec playwright install chromium)`,
      { cause: error },
    );
  }
}

function checkEngine(engine) {
  if (!ENGINES.includes(engine)) throw new Error(`unknown browser ${engine}; use ${ENGINES.join(', ')}`);
  return engine;
}

function authFile(role) {
  return path.join(requireEnv('E2E_DIR'), 'auth', `${role}.json`);
}

function shotsDir() {
  return process.env.E2E_SHOTS || path.join(requireEnv('E2E_DIR'), 'screenshots');
}

function tracesDir() {
  return path.join(path.dirname(shotsDir()), 'traces');
}

export async function traced(context, name, run) {
  await context.tracing.start({ screenshots: true, snapshots: true });
  const file = path.join(tracesDir(), `${name.replace(/[^\w.-]+/g, '_')}.zip`);
  let failed = true;
  try {
    const result = await run();
    failed = result?.verdict === 'fail';
    return failed ? { ...result, trace: file } : result;
  } finally {
    await context.tracing.stop(failed ? { path: file } : {});
  }
}

export async function launch({ engine = process.env.E2E_BROWSER || 'chromium' } = {}) {
  const browser = await loadPlaywright()[checkEngine(engine)].launch({ headless: true });
  return { browser, close: () => browser.close() };
}

export async function launchElectron({ main, cwd, args = [], env } = {}) {
  if (!main) throw new Error('launchElectron needs main');
  const options = { args: [main, ...args], cwd, env: { ...process.env, ...env } };
  options.executablePath =
    process.env.E2E_ELECTRON || createRequire(path.join(cwd || process.cwd(), 'package.json'))('electron');
  const app = await loadPlaywright()._electron.launch(options);
  const page = await app.firstWindow();
  return { app, page };
}

export async function saveState(context, role) {
  const file = authFile(role);
  fs.mkdirSync(path.dirname(file), { recursive: true });
  await context.storageState({ path: file });
  fs.chmodSync(file, 0o600);
  return file;
}

export function localize(url, locale, localeVia = 'browser') {
  if (localeVia === 'path') {
    const u = new URL(url);
    u.pathname = `/${locale}${u.pathname === '/' ? '' : u.pathname}`;
    return u.toString();
  }
  if (localeVia.startsWith('query:')) {
    const u = new URL(url);
    u.searchParams.set(localeVia.slice('query:'.length), locale);
    return u.toString();
  }
  return url;
}

export async function contextFor(browser, { role, width, locale, localeVia = 'browser', baseUrl, timezone } = {}) {
  const options = { viewport: { width, height: width <= 480 ? 844 : 900 } };
  if (role) {
    const file = authFile(role);
    if (!fs.existsSync(file)) throw new Error(`no auth state for role ${role}: ${file}`);
    options.storageState = file;
  }
  if (locale && localeVia === 'browser') options.locale = locale;
  if (timezone) options.timezoneId = timezone;
  const context = await browser.newContext(options);
  if (locale && localeVia.startsWith('cookie:')) {
    if (!baseUrl) throw new Error(`localeVia ${localeVia} needs a baseUrl`);
    await context.addCookies([{ name: localeVia.slice('cookie:'.length), value: locale, url: baseUrl }]);
  }
  if (locale && localeVia.startsWith('storage:')) {
    await context.addInitScript(([key, value]) => localStorage.setItem(key, value), [
      localeVia.slice('storage:'.length),
      locale,
    ]);
  }
  return context;
}

function trimUrl(url) {
  const i = url.indexOf('?');
  return i !== -1 && url.length - i > 200 ? url.slice(0, i) : url;
}

function findRawKeys(excluded) {
  const keyPattern = /^[a-z0-9_]+(\.[a-z0-9_]+)+$/i;
  const domain = new RegExp(`\\.(${excluded.tlds})$`, 'i');
  const file = new RegExp(`\\.(${excluded.exts})$`, 'i');
  const version = /^v?\d+(\.\d+)+$/i;
  const found = new Set();
  const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
  while (walker.nextNode() && found.size < 20) {
    const node = walker.currentNode;
    const el = node.parentElement;
    if (!el || ['SCRIPT', 'STYLE', 'NOSCRIPT'].includes(el.tagName)) continue;
    if (!el.getClientRects().length || getComputedStyle(el).visibility === 'hidden') continue;
    const text = node.textContent.trim();
    if (!keyPattern.test(text) || domain.test(text) || file.test(text) || version.test(text)) continue;
    found.add(text);
  }
  return [...found];
}

const EXCLUDED = {
  tlds: 'com|org|net|io|app|dev|co|ai|gov|edu|me|info|sa|eg|ae|uk|us|de|fr',
  exts: 'png|jpe?g|gif|svg|webp|ico|pdf|js|mjs|css|json|html?|txt|csv|zip|md|xml|mp4|mp3|woff2?|ttf',
};

export function collect(page) {
  let consoleErrors = [];
  let pageErrors = [];
  let failedRequests = [];
  let slowRequests = [];
  page.on('requestfinished', (request) => {
    const ms = Math.round(request.timing().responseEnd);
    if (ms >= SLOW_MS) slowRequests.push({ method: request.method(), url: trimUrl(request.url()), ms });
  });
  page.on('console', (msg) => {
    if (msg.type() === 'error') consoleErrors.push(msg.text());
  });
  page.on('pageerror', (error) => pageErrors.push(error.message));
  page.on('requestfailed', (request) =>
    failedRequests.push({
      method: request.method(),
      url: trimUrl(request.url()),
      failure: request.failure()?.errorText ?? 'unknown',
    }),
  );
  page.on('response', (response) => {
    if (response.status() >= 400) {
      failedRequests.push({
        method: response.request().method(),
        url: trimUrl(response.url()),
        status: response.status(),
      });
    }
  });
  return {
    async read() {
      const dom = await page.evaluate(
        ([findSrc, excluded]) => ({
          overflowX: document.documentElement.scrollWidth > window.innerWidth + 1,
          lang: document.documentElement.getAttribute('lang'),
          dir: document.documentElement.getAttribute('dir'),
          rawKeys: new Function(`return (${findSrc})`)()(excluded),
          loadMs: Math.round(performance.getEntriesByType('navigation')[0]?.loadEventEnd ?? 0) || null,
        }),
        [findRawKeys.toString(), EXCLUDED],
      );
      const result = { consoleErrors, pageErrors, failedRequests, slowRequests, ...dom };
      consoleErrors = [];
      pageErrors = [];
      failedRequests = [];
      slowRequests = [];
      return result;
    },
  };
}

export async function visit(page, url, { waitFor } = {}) {
  const collector = collect(page);
  const response = await page.goto(url, { waitUntil: 'domcontentloaded' });
  let settled = true;
  try {
    await page.waitForLoadState('networkidle', { timeout: 10000 });
  } catch (error) {
    if (error.name !== 'TimeoutError') throw error;
    settled = false;
  }
  if (waitFor) await page.waitForSelector(waitFor);
  const read = await collector.read();
  return {
    url: page.url(),
    status: response ? response.status() : null,
    settled,
    consoleErrors: read.consoleErrors,
    pageErrors: read.pageErrors,
    failedRequests: read.failedRequests,
    slowRequests: read.slowRequests,
    loadMs: read.loadMs,
    overflowX: read.overflowX,
    lang: read.lang,
    dir: read.dir,
    rawKeys: read.rawKeys,
  };
}

const clean = (s) => String(s).toLowerCase().replace(/[^a-z0-9-]+/g, '-').replace(/^-+|-+$/g, '') || 'x';

export async function shot(page, { area, slug, width, locale, locator }) {
  const dir = shotsDir();
  fs.mkdirSync(dir, { recursive: true });
  const base = `${clean(area)}-${clean(slug)}-${width}-${locale}`;
  const full = path.join(dir, `${base}.png`);
  await page.screenshot({ path: full, fullPage: true });
  const paths = { full };
  if (locator) {
    const closeup = path.join(dir, `${base}-closeup.png`);
    await locator.scrollIntoViewIfNeeded();
    await locator.screenshot({ path: closeup });
    paths.closeup = closeup;
  }
  return paths;
}

export async function a11y(page) {
  let file;
  try {
    file = requireFrom().resolve('axe-core/axe.min.js');
  } catch (error) {
    throw new Error(
      `cannot resolve axe-core from ${process.env.E2E_PW_FROM} (${error.message}); install it there with the project's package manager (e.g. pnpm add -D axe-core)`,
      { cause: error },
    );
  }
  await page.evaluate(fs.readFileSync(file, 'utf8'));
  const { violations } = await page.evaluate(
    (tags) => window.axe.run(document, { runOnly: { type: 'tag', values: tags }, resultTypes: ['violations'] }),
    WCAG,
  );
  return violations.map((v) => ({
    id: v.id,
    impact: v.impact,
    help: v.help,
    count: v.nodes.length,
    targets: v.nodes.slice(0, 3).map((n) => n.target.join(' ')),
  }));
}

export async function dialogFocus(page, dialog) {
  const inside = () => dialog.evaluate((el) => el.contains(document.activeElement));
  const focusInside = await inside();
  for (let i = 0; i < 25; i++) await page.keyboard.press('Tab');
  const trapped = await inside();
  await page.keyboard.press('Escape');
  const closesOnEscape = await dialog.isHidden();
  return { focusInside, trapped, closesOnEscape };
}

function parseArgs(argv) {
  const args = {};
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (!a.startsWith('--')) throw new Error(`unexpected argument: ${a}`);
    const value = argv[i + 1];
    if (value === undefined || value.startsWith('--')) throw new Error(`missing value for ${a}`);
    args[a.slice(2)] = value;
    i++;
  }
  return args;
}

function usage() {
  return 'usage: node ui.mjs sweep --area <area> --base <baseUrl> --paths </a,/b | @file> [--role r] [--widths 390,1440] [--locales en] [--locale-via browser] [--wait-for <selector>] [--browser chromium|webkit|firefox] [--timezone <IANA zone>] [--a11y on|off]';
}

function verdictFor(result, locale) {
  const wrongDir = RTL.includes(locale.split('-')[0]) && result.dir !== 'rtl';
  const bad =
    result.consoleErrors.length ||
    result.pageErrors.length ||
    result.failedRequests.length ||
    result.overflowX ||
    result.rawKeys.length ||
    (result.status ?? 0) >= 400 ||
    (result.a11y ?? []).some((v) => v.impact === 'serious' || v.impact === 'critical') ||
    wrongDir;
  return bad ? 'fail' : 'pass';
}

async function sweep(argv) {
  const args = parseArgs(argv);
  for (const required of ['area', 'base', 'paths']) {
    if (!args[required]) throw new Error(`missing --${required}\n${usage()}`);
  }
  const raw = args.paths.startsWith('@') ? fs.readFileSync(args.paths.slice(1), 'utf8') : args.paths;
  const paths = raw.split(/[,\n]/).map((p) => p.trim()).filter(Boolean);
  if (!paths.length) throw new Error('no paths given');
  const widths = (args.widths || '390,1440').split(',').map((w) => Number(w.trim()));
  if (widths.some((w) => !Number.isInteger(w) || w <= 0)) throw new Error(`bad --widths: ${args.widths}`);
  const locales = (args.locales || 'en').split(',').map((l) => l.trim()).filter(Boolean);
  const localeVia = args['locale-via'] || 'browser';
  const engine = checkEngine(args.browser || process.env.E2E_BROWSER || 'chromium');
  if (!['on', 'off'].includes(args.a11y || 'off')) throw new Error(`bad --a11y: ${args.a11y}`);
  const withA11y = args.a11y === 'on';

  const { browser, close } = await launch({ engine });
  try {
    for (const locale of locales) {
      for (const width of widths) {
        const context = await contextFor(browser, {
          role: args.role,
          width,
          locale,
          localeVia,
          baseUrl: args.base,
          timezone: args.timezone,
        });
        try {
          for (const p of paths) {
            const page = await context.newPage();
            const target = localize(new URL(p, args.base).toString(), locale, localeVia);
            const slugBase = p.replace(/^\/+/, '') || 'home';
            const line = await traced(context, `${args.area}-${slugBase}-${width}-${locale}`, async () => {
              try {
                const result = await visit(page, target, { waitFor: args['wait-for'] });
                if (withA11y) result.a11y = await a11y(page);
                const verdict = verdictFor(result, locale);
                const shots = await shot(page, { area: args.area, slug: `${slugBase}-${verdict}`, width, locale });
                return { ...result, path: p, width, locale, browser: engine, verdict, screenshot: shots.full };
              } catch (error) {
                return { path: p, width, locale, verdict: 'fail', error: error.message, screenshot: null };
              }
            });
            console.log(JSON.stringify(line));
            await page.close();
          }
        } finally {
          await context.close();
        }
      }
    }
  } finally {
    await close();
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try {
    const [command, ...rest] = process.argv.slice(2);
    if (command !== 'sweep') throw new Error(`unknown command: ${command ?? '(none)'}\n${usage()}`);
    await sweep(rest);
  } catch (error) {
    console.error(`ui.mjs: ${error.message}`);
    process.exit(1);
  }
}
