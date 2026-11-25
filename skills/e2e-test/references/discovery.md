# Discovery lookup

Where to find each thing, per stack. Read only the rows for the stack in front of you. Every answer goes into the plan with its `path:line`.

## Contents
1. UI surfaces
2. API surface
3. Start the stack (local)
4. Deployed target
5. Logs
6. Error trackers
7. Credentials
8. API tokens
9. OTP, 2FA, email codes
10. Database and console
11. Native and desktop apps

## 1. UI surfaces

| Stack | Routes | Roles and guards | Locales |
|---|---|---|---|
| Next.js | `app/**/page.*`, `pages/**`, `middleware.*` | middleware, layout guards, `getServerSession` | `next-intl`/`i18n` config, `messages/*.json`, `[locale]` segment |
| React Router / Vite | router file (`createBrowserRouter`, `<Route`), `src/pages` | route wrappers (`RequireAuth`, `ProtectedRoute`) | `i18next` init, `locales/*` |
| Vue / Nuxt | `router/index.*`, `pages/**` | `meta.roles`, navigation guards, `middleware/` | `vue-i18n`, `locales/*` |
| Angular | `*.routes.ts`, `*-routing.module.ts` | `canActivate` guards | `@ngx-translate`, `assets/i18n` |
| Laravel Blade / Inertia / Livewire | `routes/web.php`, `resources/js/Pages`, `resources/views` | route middleware (`auth`, `role:`, `can:`), policies | `lang/*`, `resources/lang/*` |
| Rails / Django | `config/routes.rb`, `urls.py` | `before_action`, decorators, permission classes | `config/locales`, `locale/` |
| Expo web | `app/**` (expo-router) | layout guards | `i18n` folder |

A separate portal is a separate app, subdomain, or route group with its own layout and login (admin, teacher, student, partner). RTL locales: `ar`, `he`, `fa`, `ur`; note how the locale is switched (path prefix, cookie, localStorage key, query param, browser language) because the UI tester's `localeVia` needs it.

## 2. API surface

| Stack | Routes | Auth and permission | Validation |
|---|---|---|---|
| Laravel | `routes/api.php`, `php artisan route:list --json` (read-only) | middleware (`auth:sanctum`, `role`, `can`), policies, gates | FormRequest classes, `$request->validate` |
| NestJS | `@Controller`/`@Get` decorators | guards (`@UseGuards`, `@Roles`) | DTOs with class-validator, pipes |
| Express / Fastify / Hono | `router.*`, `app.*`, route plugins | middleware order | zod/joi/yup schemas, JSON schema |
| tRPC / oRPC | routers and procedures | `protectedProcedure`, middleware | `.input(z...)` |
| Next.js | `app/api/**/route.*`, server actions | session checks in the handler | zod in the handler |
| Django / DRF | `urls.py`, routers, viewsets | permission classes | serializers |
| Rails | `config/routes.rb`, `rails routes` | `before_action`, Pundit/CanCan | strong params, model validations |
| FastAPI | `@router.*`, `/openapi.json` | `Depends` | pydantic models |
| Any | `openapi.*`, `swagger.*`, Postman collections, API tests | | |

Also list: webhooks in (route, signature header, secret's env name, replay protection), queue jobs (class, what dispatches it, queue name), scheduled commands (schedule file, cron), websockets or broadcasts (channels, auth route), uploads and downloads (limits, storage disk, signed URLs). Note the project's own error format and status conventions from an existing handler or exception renderer; testers judge responses against that, not against a generic ideal.

Also record where sent mail and notifications can be read (a mail catcher such as mailpit or mailhog and its API, the `log` mailer's file, a notifications table; on a deployed target often only the table), every flow that sends one, every screen that updates live, every export or download, and the app's timezone setting with the screens and endpoints that show, store or filter by dates.

## 3. Start the stack (local)

Look in this order: README "getting started"; `docker-compose*.yml` / `compose*.yml`; `Makefile` / `justfile` / `Taskfile`; `package.json` scripts (`dev`, `start`); `composer.json` scripts (`composer dev`); `Procfile*`; `php artisan serve` + `queue:work` + `schedule:work`; `bin/dev`; `manage.py runserver`. Record: commands in order, ports, env file to copy, migrations and seed commands, and what has to run besides the web server (worker, scheduler, websocket server, mail catcher).

## 4. Deployed target

| What | Where |
|---|---|
| Hosts and URLs | README, `.github/workflows/*deploy*`, `deploy.php`, `fly.toml`, `railway.json`, `vercel.json`, `wrangler.*`, Caddyfile/nginx configs, project memory |
| Server access | `~/.ssh/config` host aliases (names only, never keys), deploy workflow `ssh` steps, project memory (VPN or tailnet notes) |
| Deployed commit | `ssh <host> git -C <path> rev-parse HEAD`; a `/version`, `/health` or `/api/health` endpoint; a build hash or release meta tag in the HTML; `gh run list --workflow <deploy> --status success -L 1 --json headSha`; the platform CLI (`railway status`, `flyctl releases`, `vercel ls`) |
| Health | `/up`, `/health`, `/healthz`, `/api/health`, `/ready` |
| Workers and schedulers | `supervisorctl status`, `systemctl list-units '*queue*' '*worker*' '*horizon*'`, `pm2 ls`, `docker compose ps`, `crontab -l`, `php artisan horizon:status`, `php artisan schedule:list` |

## 5. Logs

| Source | Target for `sources.tsv` |
|---|---|
| Laravel | `file` or `ssh`: `<app>/storage/logs/*.log` |
| Rails | `<app>/log/<env>.log` |
| Django / Python | the `LOGGING` handlers' file paths; otherwise the process manager's output |
| Node under pm2 | `~/.pm2/logs/*.log` |
| systemd | `cmd`: `journalctl -u <unit> --no-pager --since "{since}"` (prefix with `ssh <host>` when remote) |
| Docker Compose | `cmd`: `docker compose -f <file> logs --no-color --since {since} <service>` |
| nginx | `/var/log/nginx/*error.log`, `/var/log/nginx/*access.log` |
| Caddy | the `log { output file ... }` path, otherwise journalctl for `caddy` |
| Queue workers, Horizon | supervisor `stdout_logfile` paths in `/etc/supervisor/conf.d/*.conf`, `storage/logs/horizon*.log`, `storage/logs/worker*.log` |
| Platform (Railway, Fly, Vercel, Cloudflare) | `cmd` with the platform CLI's log command and its since flag, or its connector |
| Browser console | collected by the UI tester on every page; not in `sources.tsv` |

Find the request ID header the app or proxy sets (`X-Request-Id`, `cf-ray`, a log context field); it is what ties a response to a log line.

## 6. Error trackers

| Tracker | Signs in the code | How to read it |
|---|---|---|
| Sentry | `SENTRY_DSN`, `SENTRY_LARAVEL_DSN`, `NEXT_PUBLIC_SENTRY_DSN`, `@sentry/*`, `sentry/sentry-laravel`, `sentry-sdk`, `sentry.*.config.*`, `.sentryclirc` | the Sentry MCP server's tools when the session has them; `sentry-cli`; `scripts/sentry.sh` with `SENTRY_AUTH_TOKEN` |
| Bugsnag | `BUGSNAG_API_KEY`, `@bugsnag/*`, `bugsnag/bugsnag-laravel` | its data API with a token |
| Rollbar | `ROLLBAR_TOKEN`, `rollbar` packages | its API with a read token |
| PostHog error tracking | `posthog-js` with exception capture, `captureException`, `posthog-node` | PostHog connector (`error-tracking`) |
| Axiom | `AXIOM_TOKEN`, `AXIOM_DATASET`, `@axiomhq/*`, a log drain | Axiom connector: dataset from `listDatasets`, fields from `getDatasetFields` |

The org and project slugs are in `.sentryclirc`, `sentry.properties`, the build plugin config (`withSentryConfig`, `sentryVitePlugin`), CI env, or the DSN's project id matched against the connector's project list. The environment name is what the SDK init passes (`environment:`, `SENTRY_ENVIRONMENT`, `APP_ENV`); match it to the target, never assume `production`. Report DSNs by host and project id only.

## 7. Credentials

In this order, stop at the first that works:

1. Seeders and fixtures: `database/seeders/*`, `prisma/seed.*`, `db/seeds.rb`, `fixtures/*.json|yml`, `scripts/seed*`.
2. Factories and e2e setup: `tests/e2e/**`, `playwright/**/auth*`, `cypress/fixtures`, `global-setup.*`, `storageState` files' creators.
3. README, `docs/`, `.env.example` (`ADMIN_EMAIL`, `SEED_*`, `TEST_USER_*`), project memory.
4. Create a test account through the app's own signup or invite flow, named `e2e-<role>-<date>@<a domain the project already uses for test users>`.
5. Create it through the database or a console when the server is reachable (see 10), using the app's own model and hasher.

One account per role, plus a second tenant or user for cross-tenant checks. Record which account is the main admin: its password, email and security settings are never changed.

## 8. API tokens

Find the login route and what it returns (bearer token, session cookie, JWT plus refresh). Log in once per account and save `role=token`. Cookie sessions: save the cookie as the token and set `E2E_AUTH_HEADER='Cookie: <name>={token}'`, plus the CSRF header the app needs. Mint a personal access token through the console only when login can't produce one (`$user->createToken('e2e')->plainTextToken` in tinker), and list it under "left behind" until revoked.

## 9. OTP, 2FA, email codes

Find where the challenge is stored (a `*_otps`, `verification_codes`, `password_reset_tokens`, `two_factor_*` table or column; a cache key) and how it is compared (`Hash::check` is bcrypt, `hash('sha256', ...)`, plain). Record table, column, the where clause for the account, the algorithm and the expiry column. Cache-stored codes: set them through the console with the app's own cache call. TOTP secrets: read the secret through the console and compute the code; don't replace the secret.

## 10. Database and console

| Stack | Connect | Console |
|---|---|---|
| Laravel | `.env` `DB_*`; `php artisan db` (interactive, avoid); `mysql`/`psql` with env values | `php artisan tinker --execute='...'` |
| Rails | `config/database.yml` | `bin/rails runner '...'` |
| Django | `settings.DATABASES` | `python manage.py shell -c '...'` |
| Prisma / Drizzle | `DATABASE_URL` | `psql "$DATABASE_URL"`; a `tsx` one-off script in the run folder |
| Docker | `docker compose exec -T <db> psql -At -U <user> <db>` / `mysql -N -B` | `docker compose exec -T <app> ...` |
| Remote | prefix with `ssh <host>`; read the env on the server, never copy secrets into the plan | |

Write the exact non-interactive client command that reads SQL on stdin; `otp.sh --db` and the testers use it as is. Passwords come from the environment or a client config file on that machine, never from the command line.

## 11. Native and desktop apps

| Kind | Found by | ID, screens, deep links | Build and start | Driven by |
|---|---|---|---|---|
| Expo | `expo` in `package.json`, `app.json` / `app.config.*` | `android.package`, `ios.bundleIdentifier`, `scheme`; screens in `app/**` (expo-router) or the navigator files | dev build: `<pm> expo run:android` / `run:ios`, then the bundler (`expo start --dev-client`); Expo Go only when the app has no native modules | `adb.sh`, Maestro, the Expo automation tools |
| React Native | `react-native` without `expo`, `android/`, `ios/` | `applicationId` in `android/app/build.gradle`, the Xcode target; navigators | `<pm> react-native run-android` / `run-ios`, Metro | `adb.sh`, Maestro |
| Kotlin / Java | `build.gradle*` with `com.android.application` | `applicationId`, `AndroidManifest.xml` (activities, intent filters) | `./gradlew installDebug` | `adb.sh`, Maestro |
| Swift (iOS) | `*.xcodeproj`, `*.xcworkspace`, `Package.swift` with an app target | bundle ID and URL types in `Info.plist` or the build settings; SwiftUI `NavigationStack`, storyboards | `xcodebuild -scheme <s> -destination 'id=<udid>' build`, `xcrun simctl install` and `launch` | Maestro, `idb`, the project's XCUITest target |
| Swift (macOS) | the same, with a macOS destination | bundle ID; windows, menus, settings | `xcodebuild -scheme <s> -destination 'platform=macOS' build`, `open <app>` | the project's XCUITest target |
| Flutter | `pubspec.yaml` | `applicationId`, bundle ID, routes | `flutter run -d <device>` | `adb.sh`, Maestro |
| Electron | `electron` in `package.json` | the `main` entry, `BrowserWindow` calls, the renderer's router | the project's dev script; the built main file for `launchElectron` | `ui.mjs` `launchElectron` |
| Tauri | `src-tauri/tauri.conf.json` | `identifier`, windows, the frontend's router, `invoke` commands in `src-tauri/src` | `<pm> tauri build --debug` for the binary; `<pm> tauri dev` or the frontend dev server alone | `tauri.mjs` with `tauri-driver` (Linux needs `WebKitWebDriver`, Windows `msedgedriver`; macOS has no driver), the browser for the frontend |

What the host can run decides what gets tested, so check it and write it down: `adb devices`, `emulator -list-avds`, `xcrun simctl list devices available` (macOS only), `maestro --version`, `idb list-targets`, `tauri-driver --version`. iOS and macOS apps need a Mac; on any other host they are out of reach, with that reason.

The API base URL an app talks to is baked in at build time (`EXPO_PUBLIC_*`, `app.config.*` `extra`, a `.env`, a build flavor or scheme, `tauri.conf.json`, an Electron env). A deployed target means a dev build pointed at the deployed API; an Android emulator reaches the host's local stack at `10.0.2.2`, a physical device needs `adb reverse tcp:<port> tcp:<port>`. Locales: Android per-app locale (`adb.sh set locale`), iOS launch arguments (`-AppleLanguages '(ar)' -AppleLocale ar`), or the app's own switcher.

Device logs are evidence too: logcat for Android, `simctl spawn <udid> log show` for iOS, `log show` and `~/Library/Logs/DiagnosticReports` for macOS, the bundler output for JS errors, the main-process output for Electron, and the app's own log file under the platform's app-data folder for Tauri and Electron.
