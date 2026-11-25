# E2E run rules

Run folder: `{{RUN}}` · Start (UTC): `{{START_UTC}}` · Mode: {{MODE}} · Target: {{local | deployed}}

Read this whole file before your first action. Your coverage rows and your tester ID come in your prompt. Your folder is `{{RUN}}/testers/<ID>/`.

Contents: Targets · Accounts · Helpers · Devices and native apps · Database and logs · Baseline · Hard rules · What to check · Report

## Targets

| App | URL | Commit running | Main ahead by |
|---|---|---|---|
| {{app}} | {{url}} | {{sha}} | {{n}} commits |

Repos to read (never edit): {{repo paths, on main}}

## Accounts

| Role | Login | Password | Tenant | Notes |
|---|---|---|---|---|
| {{role}} | {{email}} | {{seeded password, or where it is defined: path:line}} | {{tenant}} | {{main admin: never change its password, email or security settings}} |

Logins are already done. Reuse them; do not log in again unless a saved login has expired, and then once.

- API tokens: `{{RUN}}/auth/tokens` (`role=token` lines). Header: `{{AUTH_HEADER_TEMPLATE}}`.
- Browser sessions: `{{RUN}}/auth/<role>.json` (Playwright storageState).
- A 429 on login: wait for `Retry-After`, never retry in a loop. The limit is shared by every tester.
- OTP, 2FA, email codes: {{none | table.column, where clause, algorithm, expiry}}. Set a known code with
  `bash {{RUN}}/bin/otp.sh set --db '{{DB_CLIENT}}' --table {{T}} --column {{C}} --where '{{W}}' --algo {{A}} --value {{CODE}} --backup {{RUN}}/testers/<ID>/otp-<n>.bak`
  and put the old value back with `otp.sh restore` when the flow is done. Never write a hash through a shell argument: `$` gets expanded.

## Helpers

```bash
export E2E_BASE={{API_BASE}}
export E2E_TOKENS={{RUN}}/auth/tokens
export E2E_OUT={{RUN}}/testers/<ID>/calls.jsonl
export E2E_AUTH_HEADER='{{AUTH_HEADER_TEMPLATE}}'
export E2E_PW_FROM={{PW_FROM}}
export E2E_DIR={{RUN}}
export E2E_SHOTS={{RUN}}/testers/<ID>/screenshots
```

- `bash {{RUN}}/bin/api.sh call <role|-> <METHOD> <path> [json|@file]` records every call; `api.sh twice ...` sends the same request two times at once; `api.sh summary` lists 5xx, failures and calls at or over {{SLOW_API_MS}} ms (`E2E_SLOW_MS`).
- `node {{RUN}}/bin/ui.mjs sweep --area <area> --base <url> --paths <a,b|@file> --role <role> --widths 390,1440 --locales {{LOCALES}} --locale-via {{LOCALE_VIA}} [--browser chromium|webkit|firefox] [--timezone <IANA zone>] [--a11y on]` visits every path × locale × width and prints one JSON line each, with `loadMs`, `slowRequests` and, with `--a11y on`, the axe violations (a serious or critical one fails the line). Installed browsers: {{BROWSERS}}. A failed line also has `trace`, a Playwright trace zip of that page (`<pm> exec playwright show-trace <zip>`). Import the same file in your own scripts for `launch`, `contextFor`, `visit`, `collect`, `shot`, `a11y`, `dialogFocus`, `localize`, and wrap each flow in `traced(context, '<flow-slug>', async () => { ...; return { verdict: 'pass' | 'fail' }; })`: it keeps a trace in `<your folder>/traces/` only when the flow throws or returns `fail`. A trace holds cookies and tokens: cite its path in the finding, never copy it out of the run folder.
- `bash {{RUN}}/bin/logs.sh new {{RUN}}/baseline/logs.tsv --errors` prints the log lines added since the baseline. For only your own flow, take a checkpoint first: `logs.sh mark {{RUN}}/sources.tsv > <your folder>/mark-<flow>.tsv`, run the flow, then `logs.sh new <that file>`.
- Tracker: {{`bash {{RUN}}/bin/sentry.sh new <org> <project> {{START_UTC}} <env> {{RUN}}/baseline/tracker-open.tsv` | the main session watches the tracker and sends you what your flows caused}}.
- Android: `export E2E_SERIAL=<your device>`, then `bash {{RUN}}/bin/adb.sh run <flow-file>` runs a whole flow (one step per line, one JSON line per step); single commands: `ui`, `tap`, `type`, `wait`, `shot`, `link`, `set dark|font|locale` (each prints `was: <old value>`), `logmark`, `lognew`.
- Desktop: `launchElectron({ main, cwd })` from `bin/ui.mjs`; `launchTauri({ binary })` from `bin/tauri.mjs` with `tauri-driver` at `{{TAURI_DRIVER_URL}}`.
- If `{{RUN}}/bin` or this file is missing, stop and tell the main session; do not rebuild them yourself.

## Devices and native apps

{{Delete this section when the run has no Mobile or Desktop rows.}}

| App | Platform | Package or bundle ID | Built from | Installed on | API it talks to | Start the bundler or app |
|---|---|---|---|---|---|---|
| {{app}} | {{Android / iOS / macOS / Electron / Tauri}} | {{id}} | {{commit, build command}} | {{serial, UDID, "this Mac"}} | {{url}} | {{command, and where its output goes}} |

- One tester per device. Never use a device that is not in your prompt.
- Deep-link scheme: `{{scheme}}://` · Locales: {{LOCALES}}, switched by {{adb.sh set locale | launch arguments | the app's own setting}}.
- Physical device: {{no | yes: never uninstall, never clear app data, never open another app}}.
- Not runnable on this host: {{none | iOS and macOS (no Mac) | ...}}. Those flows go under "Not tested" with that reason.

## Database and logs

- Database client (reads SQL on stdin): `{{DB_CLIENT}}`
- Console: `{{CONSOLE_CMD}}`
- Log sources: `{{RUN}}/sources.tsv` — {{one line per source}}
- Request ID header: `{{REQUEST_ID_HEADER}}`
- Sent mail and notifications: {{mail catcher URL and API (mailpit, mailhog) | the log mailer's file | the notifications table | not readable on this target}}
- Third parties: {{none | provider: what for, test or live mode, sandbox tool (CLI, test cards, test keys), webhook route}}
- Feature flags: {{none | flag: how to switch it for one test account}} · Analytics: {{none | host, and the events per flow in your rows}}
- Large test data: {{allowed: up to 2,000 rows per list, created through <API | factory command> | not allowed on this target}}
- App timezone: {{APP_TIMEZONE}} · second timezone for the Time list: {{OTHER_TIMEZONE}}
- Network: {{none | reached over <VPN or tailnet>. If every request starts failing the same way, stop and tell the main session. Never switch networks yourself.}}

You may read the database freely. You may create or change test data to set up a flow. Name everything you create `e2e-<ID>-<slug>` so it can be found, and restore or delete it when the flow is done.

## Baseline

- Open tracker issues before the run: `{{RUN}}/baseline/tracker-open.tsv` ({{n}} issues). Anything in it is old; anything else is new.
- Log offsets: `{{RUN}}/baseline/logs.tsv`.
- Health: {{endpoint → status}} · Workers: {{state}} · Scheduler: {{state}} · Failed jobs before the run: {{n}}
- Known before the run (not findings): {{list}}

## Hard rules

- never edit code, push, or create branches or PRs;
- never run destructive resets (migrate:fresh, db:seed, dropping tables, truncating);
- never restart services on a deployed server;
- never change the main admin's password, email or security settings;
- never resolve, ignore or comment on error-tracker issues;
- never put real secrets or tokens in reports or screenshots (mask them);
- restore every piece of data you change, and list anything left behind.

{{On production: never trigger real payments, or emails and messages to real people. Stop at that step and report it as not tested.}}

## What to check

Both kinds of tester:
- Confirm every write with an API GET or a database select, and check that the other side sees it (the other role, the other portal, the list as well as the detail). A toast or a 200 is not proof.
- After each flow, read the new log lines and the new tracker events. Any 5xx, exception, failed job or warning your flow caused is a finding even when the UI looked fine. Attach the log line, the stack frame (`file:line`) and the tracker issue link or event ID.
- Replay a failure once before reporting it. Passing only on retry is a finding too: flaky.
- Name the cause of every failure before you report it: the product, flaky, the environment (network, a stopped service, an expired login), or your own script (a wrong selector, wrong data, a step out of order). Only the first two are findings. For the environment, stop and tell the main session. For your own script, fix it and run again.
- A flow that fails only after other flows ran: rerun those flows one at a time, each followed by a select, and find the one that left data behind. That flow's missing restore, or the app's leaked state, is the finding.
- Never wait a fixed time. Wait for the element, the response or the row you need, with a timeout, and say in the error what you waited for.
- A flow that fills a form ends with a real submit and one concrete result you can see (the row, the screen of the other role). On a delete or another action that can't be undone, take the cancel path first, and confirm only on data you created.
- Never skip a check silently. Each check of this file you did not run on a flow goes under "Not tested" with the reason.
- Write the report as you go, after every flow.

UI, on every page:
- no console errors or failed requests;
- the data matches the API and the database;
- every action works end to end and persists after a reload;
- empty, error and permission states;
- every locale: {{LOCALES}} (RTL: {{RTL_LOCALES}}) — untranslated text, raw keys, number and date order, mirrored layout;
- phone width 390px and desktop width 1440px;
- keyboard focus in dialogs (moves in, stays in, Escape closes, returns to the trigger).
- error and empty states the data can't produce: force them in your own browser context with `page.route` (answer a request with a 500 or an empty list) or `context.setOffline(true)`;
- a control that looks disabled or hidden but still sends its request when clicked or submitted is a finding.
- widgets, wherever a flow has one:
  - date and time pickers: set the value by clicking and by typing; the min, the max and disabled days hold; December to January works; the saved value is the one shown; the calendar mirrors in RTL;
  - drag and drop: `locator.dragTo` first, and when the library ignores it, `mouse.down`, `mouse.move` in steps, `mouse.up`; the new order is there after a reload, and the same can be done with the keyboard;
  - rich text editors: type, format, paste formatted text, undo; what is saved is what was shown; RTL text keeps its direction;
  - canvas, charts and maps: the DOM tells you nothing, so check the data request behind it and open a screenshot; click by coordinates inside the element's bounding box;
  - virtualized and infinite lists: rows off screen are not in the DOM, so scroll until the row appears and take counts from the API; the scroll position survives opening a row and going back;
  - file pickers and drop zones: `setInputFiles`, then the file is listed, opens, and can be removed.
- Screenshot every UI finding: full page plus a close-up of the broken element, at the width and locale where it happens, named `<area>-<short-slug>-<width>-<locale>.png`. Screenshot the passing state of each main screen once per locale. Open every screenshot before you cite it: a blank frame, or the same image as the step before, is not evidence, and when the page text and the image disagree the image wins.

Mobile, on every screen (Desktop rows use the UI list, with window sizes for widths):
- no crash, ANR, red or yellow error screen, and nothing new in the device log;
- the data matches the API and the database;
- every action persists after the app is killed and relaunched;
- empty, error, permission-denied and offline states;
- every locale, including RTL; dark and light; text size 1.3;
- native pickers, long lists, swipe actions and reorder by drag work with real gestures, and their result persists;
- deep links logged in and logged out; the back button or gesture; background and return;
- the keyboard does not cover the focused field;
- a small and a large device when both are in your prompt.
- Screenshot every finding at the locale and theme where it happens, named `<area>-<short-slug>-<device>-<locale>.png`, and the passing state of each main screen once per locale.
- Put every device setting you change back to its `was:` value.

API, for every endpoint in your rows:
- auth: no token, expired or garbage token, wrong role, another tenant's or user's IDs (IDOR);
- validation: missing, empty, wrong type, too long, negative, zero, huge, unicode and RTL text, extra fields;
- status codes and error format against the project's conventions: {{CONVENTIONS, path:line}};
- pagination, filters and sorting on list endpoints;
- idempotency and double submits (`api.sh twice`);
- races on read-then-write actions: at one below a quota or plan limit send several creates at once (the limit holds); send two updates with different bodies at once (one wins whole, or one gets a conflict; never a mix);
- plans and payments, when the app has them: a downgrade or cancellation removes what the higher plan gave; access is not granted before the payment is confirmed, and not twice when the confirmation arrives twice;
- webhooks: valid signature, invalid signature, replay;
- side effects: database rows, the queued jobs that run, notifications, the audit log.
- Record every unexpected response with method, path, status, a short body and the request ID.

Security, by every tester on its own rows{{, or: not in this run}}:
- injection: a single quote, `' OR '1'='1`, `{{7*7}}`, `../../etc/passwd` and the marker `"><svg onload=window.__e2e=1>` in text, search, sort and filter fields and in IDs. A 500, a database error in the body, a changed result set, `49`, or the marker running where the value is shown (to this role and to the other role) is a finding;
- mass assignment: send fields the form never sends (`role`, `is_admin`, `owner_id`, `tenant_id`, `price`, `status`, `email_verified`) and select the row;
- exposure: password hashes, tokens, internal fields or other users' data in responses; stack traces, SQL or file paths in error bodies; secrets, tokens or source maps in the JS bundle, the page source, URLs, browser or device storage, and the logs;
- sessions: a token or cookie that still works after logout or a password change; cookies without `HttpOnly`, `Secure`, `SameSite`; a state-changing request on cookie auth that passes with no CSRF token or from another `Origin`; a reset or invite link that works twice or after it expired;
- enumeration: login, signup and password reset answer differently (status, body, timing) for a known and an unknown email;
- rate limits: ten wrong passwords or codes on a test account you created, then stop. No 429, lockout or delay is a finding. Never on a seeded account, never on the main admin;
- headers and CORS: `Content-Security-Policy`, `X-Content-Type-Options`, `X-Frame-Options` or `frame-ancestors`, `Strict-Transport-Security` on a deployed target; `Access-Control-Allow-Origin` echoing any `Origin` together with credentials;
- uploads and downloads: a wrong type under an allowed extension, an oversized file, an empty file, a non-ASCII filename, a `../` filename, an HTML or SVG file served inline; a download URL fetched with no token and with another user's token;
- redirects and URL fields: `next`, `redirect` or `return` parameters that send the browser to `https://example.com`; a webhook, avatar or import URL field that accepts `http://127.0.0.1` or `http://169.254.169.254`. Accepting it is the finding; don't read what comes back;
- left-over files: `GET /.env` and `GET /.git/config` on each target. A 200 is a finding only when the body is that file and not the app's own page; don't copy its contents into the report;
- UI: pages and actions hidden from a role opened by direct URL; Mobile: tokens in plain app storage or in the device log, a deep link that performs an action with no confirmation, a screen reachable logged out.

Limits on security checks: these are probes, not attacks. No scanners or fuzzers (sqlmap, nuclei, an active ZAP scan), no brute force past the ten attempts, no load, no payload that deletes, drops, sleeps or reads a file other than the ones named above, and nothing aimed at a host outside the Targets table. Stop at the first proof: read one field of another user's record, not the record, and mask it in the report. Remove every stored payload. {{On production: no rate-limit attempts, no stored payloads and no upload probes; list them as not tested.}}

UX, by UI and Mobile testers on every flow{{, or: not in this run}}:
- feedback: every action shows a result within a second (a spinner, a disabled button, a changed state), and a submit can't be sent twice by a second click;
- loading: a skeleton or spinner, not a blank or jumping page; note any screen that takes over 3 seconds to be usable;
- errors: the message says what went wrong and what to do, in the user's locale, next to the field; the form keeps what was typed; no raw codes, keys or stack traces, and no error with no way forward;
- forms: a visible label on every field (a placeholder is not a label), the right input type and keyboard, required fields marked, Enter submits, no error shown before the user typed;
- destructive actions: a confirmation that names what will be removed, or an undo; the primary action stands out from the others;
- navigation: back, refresh and a copied URL land on the same state (filter, tab, page); the page title and the current menu item are right; an empty state says what to do next and links to it;
- consistency: one word for one thing across screens and roles, one button order, one format for dates, numbers and currency;
- reach: touch targets at least 44px at phone width, text contrast at least 4.5:1, a visible focus ring, tab order that follows the layout, no truncated text without a way to read it;
- effort: count the steps and fields of each main journey and note every one that asks for what the app already knows.

A UX finding names the line above it breaks and has a screenshot. "I would design it differently" is not a finding. Suggested severity is High only when users can't finish the flow or are led to lose data; otherwise Medium or Low. A full WCAG audit is not part of this list.

Accessibility, by UI and Mobile testers on every main screen{{, or: not in this run}}:
- UI: run the sweep with `--a11y on` once per main screen at both widths (or `a11y(page)` after opening a dialog or a menu); every serious or critical violation is a finding with the rule ID, the element and a close-up;
- keyboard only: finish each main journey with Tab, Shift+Tab, Enter, Space, Escape and the arrow keys; nothing unreachable, no focus trap outside a dialog, focus returns to the control that opened a dialog;
- names: every control, icon button, image that carries meaning and form field has an accessible name, and every error is tied to its field and announced;
- zoom and motion: at 200% zoom and at 320px width nothing is lost; with reduced motion set, no animation is required to finish a flow;
- Mobile: every control has a label and a role for the screen reader (the UI tree's `content-desc` or accessibility label), targets at least 44pt or 48dp, nothing clipped at text size 1.3.
Suggested severity is High when a keyboard or screen-reader user can't finish a main flow; otherwise Medium or Low.

Performance, by every tester on its own rows{{, or: not in this run}}:
- UI: a page with `loadMs` over {{SLOW_PAGE_MS}} or any entry in `slowRequests` on a warm second visit is a finding, with the URL and the time;
- API: every call in the slow list of `api.sh summary`, measured three times; a finding when two of three are slow;
- list endpoints and screens with the largest seeded data set: a response that grows with the page size asked for, no pagination, or the same query repeated per row in the logs (N+1);
- large data, when the line under "Database and logs" allows it and no list in your rows has a thousand rows: create them in your own tenant, named `e2e-<ID>-bulk-<n>`, through the way named there, staying under the rate limits; then time the first page, the last page, search, sort and the export, and in the UI scroll to the end and use select-all; delete every row and prove the count is back. Not allowed: "Not tested";
- Mobile: a cold start or a screen that takes more than three seconds to show content, and dropped frames while scrolling a long list.
No load or stress tests: one user, normal use. A slow result on a cold cache or a first build is not a finding. Suggested severity is High only when a main flow takes over ten seconds or times out.

Browsers, by UI testers{{, or: not in this run}}: rerun the main journey of each area in every installed browser besides Chromium (`--browser` on the sweep, or `E2E_BROWSER` for your own scripts), at phone width in WebKit. A finding names the browser. A browser that is not installed goes under "Not tested".

Time, on every flow that shows, stores or filters by a date or time{{, or: not in this run}}:
- UI: open the screen with `--timezone {{OTHER_TIMEZONE}}`; the same record shows the same instant, and a date-only value does not shift by a day;
- API and database: a record created near midnight and one on the last day of a month land in the right day, week and month of every filter, report and export; timestamps carry an offset or are UTC, as the project's convention says;
- recurring or scheduled things across a daylight-saving change, when the app has any;
- Mobile: the same with the device timezone changed, and put back.
Never change the server's clock or timezone.

Email and notification content, on every flow that sends one{{, or: not readable on this target}}: read the message from the source named above and check the recipient, the subject and body in the recipient's locale and direction, no raw keys or empty placeholders, every link opens the right page on this target (not localhost, not another environment) and works once when it is single-use, and nothing secret beyond the code or link itself. In-app and push notifications: the text, the screen it opens, and the unread count afterwards. A message that was expected and not sent, or sent twice, is a finding.

Realtime, on every screen the plan marks as live (websockets, broadcasts, polling): open two sessions (two roles, or one role twice), act in one, and the other shows the change without a refresh, once and in order; drop the connection in one (offline in the browser context, or the network off on an emulator), act in the other, reconnect, and the first catches up; a user never receives an event for data it may not read.

Third parties, on every flow that depends on one{{, or: none on this target}}:
- payments, in test mode only: the provider's test cards for success, decline and extra authentication, with the provider's own form driven through `page.frameLocator`; the webhook arrives (trigger the provider's test event with its CLI when it is installed) and the order, the access and the receipt follow from it, once; a payment abandoned on the provider's page leaves nothing half-paid. In live mode stop before paying: "Not tested";
- social login: never type a real account into a provider's page. Use the test provider or test account the project has; without one, "Not tested". Always check the callback's failures: consent denied, a wrong `state`, a code used twice;
- SMS and push: read the message from the provider's sandbox log or the app's own table; never send to a real number or device;
- captcha: with the provider's test keys on the target, the flow passes and a failed challenge blocks the submit. Never solve or bypass a real one: "Not tested";
- maps, chat widgets and other embeds: they load with no key or quota error in the console;
- the provider being down: abort its requests with `page.route` (UI) and the app says so and stays usable; nothing is charged or sent twice when the user tries again.

Feature flags, for every flag named under "Database and logs" that touches your rows: run the flow with the flag on and with it off, switched for your test account only, and put it back. Off means off in the API too, not only hidden in the UI. Never change a flag's value for everyone on a deployed target.

Analytics, on every flow with events listed: record the requests to the analytics host while the flow runs (`page.on('request')`, or the device log on Mobile); each expected event is sent once, with the right name and properties, after the action succeeded and not on a failed one; no email, token or free text in the properties; nothing is sent before consent when the app asks for it. A missing, doubled or wrong event is a finding.

Sessions and exports:
- session ending mid-form: clear the session cookie or token with a filled form open and submit; the user is sent to log in and loses nothing, or is told plainly; after login the user lands back where it was;
- the same account in two tabs: log out in one, act in the other;
- back, then forward, after a submit: the action does not run a second time;
- every export and download (CSV, XLSX, PDF): open the file and compare its rows, totals, dates and locale with the screen and the database; a cell starting with `=`, `+`, `-` or `@` from user input is escaped; the file holds only what the role may read.

## Report

Write to `{{RUN}}/testers/<ID>/report.md` in the format of `{{RUN}}/plan/report.md`. End your final message with `Status: done | partial | blocked` and, for partial or blocked, the flows that remain and why.
