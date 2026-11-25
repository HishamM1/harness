---
name: e2e-test
description: End-to-end tests a whole project, local or deployed - web apps, APIs, mobile apps (Expo, React Native, Swift, Kotlin, Flutter, on Android through adb and on iOS simulators) and desktop apps (Electron, Tauri, macOS). Builds the test plan from the code (UI surfaces, native screens, API routes, flows, roles), runs parallel UI testers (Playwright), native testers (one per device) and API testers while watching the logs and the error tracker, with security, UX, accessibility and performance checks, then triages the findings and files issues, or retests the issues it filed before. Use when the user says "/e2e-test", "e2e test", "test everything", "QA the app", "test the deployed app", "test the mobile app", "test on the emulator", "test the desktop app", "full regression", "retest the issues", or asks to test a portal, an app, a flow or the API end to end, even when they don't name this skill. Not for checking one changed flow before a push (browser-tester) or for writing test files (feature-test-writer).
---

You run an end-to-end test of the project in the current directory. You are the lead: subagents discover, test, observe and draft; you decide, verify, file and report. Testing never changes code. Routing of anything not named here follows `rules/delegation.md`.

`$SKILL` below is this skill's base directory. `$RUN` is the run folder you create in step 0. `$KEEP` is its copy outside the scratchpad.

## The only questions you ask

1. Local or deployed, when the target can't be found (see Target).
2. Tracker, assignees, labels and screenshot location, on the first run in a project only; then saved to project memory.
3. One OK before filing issues.
4. Anything destructive or outward-facing you were not explicitly told to do.

Decide everything else yourself and state the default in one line. Credentials, URLs, log locations and database access are found, not asked for; ask only when every route in `references/discovery.md` failed, and say what you tried.

## 0. Set up the run

1. Parse the free text after `/e2e-test`:
   - `local`, `deployed`, or a URL sets the target.
   - `retest` sets retest mode (go to Phase 7 after steps 0–2).
   - `api only`, `ui only`, `mobile only`, `desktop only`, `android`, `ios`, a portal or app name, a flow name ("the billing flow") sets scoped mode: only those areas, flows, that layer or that platform. Nothing named means full mode: every layer the project has (UI, API, Mobile, Desktop), every area.
   - `security only`, `ux only`, `accessibility only` or `performance only` keeps every layer and area but runs only that check list (UX and accessibility have no API rows); `no security`, `no ux`, `no accessibility`, `no performance` or `no browsers` drops one. By default every tester runs every list of the rules file that applies to its rows: functional, Security, UX, Accessibility, Performance, Browsers, Time, Email and notification content, Realtime, Sessions and exports.
   - `changed`, `since <ref>` or a PR number sets changed mode: only the flows the changed files reach. The file list is `git diff --name-only <base>...HEAD` (local: base is the given ref, else the merge-base with main) or `<commit of the last kept run>..<deployed commit>` (deployed). The planners get the list. A changed file no planner can tie to a flow (a layout, auth middleware, a base model, a migration, a lockfile) turns that layer back to full mode; say so.
   - `resume` continues the newest kept run that is not finished (see Kept runs).
   - `budget <time>` or `max <n> testers` sets a limit (see Budget).
2. Create the run folder and copy the helpers in. The scratchpad can be wiped mid-session; whenever `$RUN/bin` or `$RUN/rules.md` is missing, run this block again and rebuild the rules file from `coverage.md` and the baseline (or re-take the baseline and say so).

```bash
RUN="<scratchpad>/e2e-$(date -u +%Y%m%d-%H%M)"
KEEP="$HOME/.local/state/e2e-test/<project folder name>/$(basename "$RUN")"
mkdir -p "$RUN"/{bin,plan,baseline,auth,testers,issues} "$KEEP"
chmod 700 "$RUN/auth" "$KEEP"
cp -r "$SKILL"/scripts/. "$RUN/bin/"
cp "$SKILL"/templates/*.md "$RUN/plan/"
```

`$RUN/bin` then holds `api.sh` (API calls), `ui.mjs` (Playwright, also Electron), `tauri.mjs` (Tauri through tauri-driver), `adb.sh` (Android), `logs.sh`, `otp.sh` and `sentry.sh`. Run them; read one only when its usage text is not enough.

3. Read project memory for an `e2e-test-config` entry (tracker, assignees, labels, screenshot location, deploy notes). If it exists, don't ask those again.

### Kept runs

The scratchpad dies with the session, so the run is copied out. After every phase and whenever a tester finishes, update `$RUN/state.md` (mode, target and commit, start time, current phase, each tester's status and remaining flows, minutes each tester took, issues filed, `Finished: no`) and copy:

```bash
tar -C "$RUN" --exclude=./auth --exclude=./bin --exclude=./pw --exclude='./wt-*' --exclude=traces -cf - . | tar -C "$KEEP" -xf -
```

Logins, tokens and traces are never kept. Phase 8 sets `Finished: yes`. Keep the last five runs of a project and delete older ones.

- **Resume.** Take the newest folder whose `state.md` says `Finished: no`, create a new `$RUN`, copy the kept files into it, run the step 0.2 block, and log in again (step 3 of Phase 1). Read the target's commit: when it moved, say so and put both commits in the report. Finished testers are not run again. An unfinished tester is launched new with its old report and "continue from your report; remaining flows: ...". Keep the old baseline and start time; take a second log mark for the new window and give the observer both.
- **Compare.** In Phase 5 give the triager the newest finished run of the same target. A flow that passed there and fails now is marked `regression` in its issue title. Passing-state screenshots with the same file name: the same bytes mean unchanged; otherwise open both, and a moved, missing or broken element is a finding, different data is not.

### Budget

Count testers, not money: a tester is the unit of time and cost. Estimate the run as testers × the minutes a tester took in the last kept run (first run: say that there is no measurement yet, and give 20–40 minutes per tester as a guess), with 3–4 running at a time, and put it in the Phase 1 summary. With a limit, or with more than 12 testers, order the rows by risk (money, auth and permissions, cross-role, changed files, then the rest), launch in that order, and stop launching at the limit. Don't cut a running tester short. What is left goes under "not tested" with the reason "budget", and `resume` picks it up.

### Target

If the target isn't stated, look for a deployed URL in the README, deploy workflows in `.github/workflows`, project memory and `.env*` files (`APP_URL`, `NEXT_PUBLIC_*_URL`, `VITE_*_URL`, `FRONTEND_URL`). Exactly one deployed environment found: use it and say so. None, or more than one: ask one question, "local or deployed", with the URLs you found as options. That question is the whole reply: one line per option, and no other request or condition until it is answered.

A target that looks like production with real users: say so in the Phase 1 summary, keep every write inside the test accounts' own data, and never trigger real payments, or emails and messages to real people. Stop the flow at that step and report it as not tested.

## Phase 1: Discover (no questions)

Launch e2e-planner agents in one message, one per part, each writing its part to `$RUN/plan/<part>.md` and returning a short summary. Give each the repo paths, the target, the scope, and `$SKILL/references/discovery.md`.

| Part | Covers |
|---|---|
| `ui` | every frontend app or portal, its routes, its roles, its locales; the UI flows |
| `native` | every mobile and desktop app: kind, platforms, package or bundle ID, screens, deep links, locales, the API it is built against, how to build and install it, what this host can run; the app flows. Only when the repos hold one (`app.json`, `android/`, `*.xcodeproj`, `pubspec.yaml`, `electron` in a manifest, `src-tauri/`) |
| `api` | every route with method, auth, permission and validation; webhooks, queue jobs, scheduled commands, websockets or broadcasts, uploads and downloads; the API-only flows |
| `env` | how to start the stack (local) or the hosts, deployed commit and server access (deployed); log sources; error tracker; database access; health endpoints, workers, schedulers |
| `access` | accounts per role and how each logs in; API token route; OTP or 2FA storage; tenants (two tenants or users for IDOR checks) |

Every part also lists what it finds of: third parties the flows depend on (payments, social login, SMS, push, maps, captcha) with the mode the target runs them in (test or live, from the key's prefix or the env name, never the key) and the sandbox tools present; feature flags (name, where it is read, how to switch it for one account); analytics events (name, the flow that fires it, the host it goes to).

Skip `ui` for "api only" and narrow `api` for "ui only" to the endpoints the UI calls. In scoped mode the planners still map the neighbours of the named area, because cross-role effects land there.

Flows to look for: real journeys per role; state changes (create, edit, cancel, pay, refund, archive, restore); permission boundaries; cross-role effects (a change one role makes must show up for the role that sees it); API-only flows (a sequence of calls, a webhook in followed by its side effects, a job run followed by its result).

Then, yourself:

1. Re-read the cited `path:line` for anything you will act on (login route, OTP table, database command, log path). An uncited claim is not a fact yet.
2. **Environment.**
   - Local: never use the user's checkout. `git worktree add "$RUN/wt-<repo>" <main branch>` for each repo, install with the lockfile's package manager, and start the stack there on its own ports or compose project name (`-p e2e`), with its own database. Migrating and seeding that fresh database is fine: it is yours. Leave the user's running stack alone.
   - Deployed: record the hosts, the deployed commit of each app (`git rev-parse HEAD` on the server, a `/version` endpoint, a build hash in the HTML, or the last successful deploy run) and how far main is ahead of it (`git log --oneline <deployed>..origin/main | wc -l`). Confirm ssh, database and log access with one read-only command each.
3. **Accounts.** Get one working login per role, in the order in `references/discovery.md` (seeders first; create a test account only when none exists). Log in once per account, then save what the testers reuse:
   - API: `role=token` lines in `$RUN/auth/tokens` (mode 600). Log in through the API; mint a personal access token through the console only when login can't produce one.
   - UI: Playwright storageState per role in `$RUN/auth/<role>.json`, saved with `saveState` from `bin/ui.mjs`.
   - OTP, 2FA, email codes: don't read mail. Put a known code on the newest challenge with `bin/otp.sh set ... --backup`, use it, then `bin/otp.sh restore`.
4. **Playwright.** It must resolve from a folder whose `node_modules` has `playwright`, and the browser must match that package version. Use the project's frontend folder when it already has it; otherwise install into `$RUN/pw` with the project's package manager (never npm in a pnpm, yarn or bun repo), then `<pm> exec playwright install chromium`. That folder is `E2E_PW_FROM`. `axe-core` must resolve from the same folder: when the project's folder has Playwright but not `axe-core`, install both into `$RUN/pw` and use that instead (never add a dependency to the project). Install `webkit` and `firefox` the same way when the host supports them; a browser that will not install is written into the rules file as not installed, not worked around.
5. **Devices and native apps** (only with Mobile or Desktop rows; section 11 of `references/discovery.md`).
   - Check what this host can run before planning rows on it: `adb devices`, `emulator -list-avds`, `xcrun simctl list devices available`, `maestro --version`, `tauri-driver --version`. iOS and macOS apps need a Mac. What the host can't run goes under "Out of reach" with the reason; don't install SDKs, emulator images or drivers unasked, say what is missing.
   - Use an emulator or simulator, started by you. A physical device only when the user named it; it is theirs, so nothing on it is cleared or uninstalled.
   - Build a dev or debug build from the worktree (local) or from the deployed commit pointed at the deployed API (deployed), and install it on each device. Never a store or TestFlight build, and never submit one. A build that takes more than a few minutes runs in the background while the other layers test.
   - Log in once per role per device through the app, or reuse the API token when the app accepts a deep link or dev menu for it. Mobile flows that need two roles use the API or the web portal for the other side.
   - One device per native tester. Two devices (a small and a large one, or Android and iOS) mean two testers, and they must not write the same records.
   - Desktop: build the Electron main file or the Tauri debug binary; for Tauri start `tauri-driver` yourself and put its URL in the rules file.
6. **Observability.** Write `$RUN/sources.tsv` for `bin/logs.sh` (`name<TAB>kind<TAB>target`, kinds `file`, `ssh`, `cmd`). For the error tracker, find the org, project and environment that match the target through its connector or CLI (the Sentry MCP server's tools when the session has them, `bin/sentry.sh` with `SENTRY_AUTH_TOKEN`, PostHog, Axiom). A tracker in the code but no way to read it: say so in the summary and go on with logs only; don't ask for a token unless the user wants tracker coverage.
7. **Coverage file.** Merge the parts into `$RUN/coverage.md` from `templates/coverage.md`: areas × roles × flows, each row marked UI, API, Mobile or Desktop with a tester ID (U, A, M, D); the devices; the log sources and the tracker project. Every route the `api` part found is in the file, health and login included: in a flow row or under "API surface not tied to a flow". Split testers by area, role and layer so no two write the same records; a tester holds 6–12 flows.

Show the user a short summary, not the file, in at most 15 lines and with the path of `coverage.md`: target and commit, counts (apps, routes, flows, testers, UI vs API), the areas, the log sources, the tracker, the third parties and their mode, the estimate (see Budget), and anything out of reach. Bugs you suspect from reading the code are not part of it; they are what the testers check. Continue without waiting unless something needs a decision.

## Phase 2: Baseline

Before any tester runs:

```bash
bash "$RUN/bin/logs.sh" mark "$RUN/sources.tsv" > "$RUN/baseline/logs.tsv"
bash "$RUN/bin/sentry.sh" open <org> <project> <environment> > "$RUN/baseline/tracker-open.tsv"
```

- The start time in UTC is the `#start` row of `baseline/logs.tsv`.
- With a tracker connector instead of `sentry.sh`, save its list of unresolved issues for the environment (id, title, last seen) to `baseline/tracker-open.tsv`.
- Check the health endpoints, that queue workers and schedulers are running (`supervisorctl status`, `systemctl is-active`, `horizon:status`, `pm2 ls`, a recent scheduler log line), and the failed-jobs count. A dead worker is the first finding, and it changes what the testers can prove: tell them.
- Deployed over a VPN or tailnet: note the route that works (`tailscale status`, the interface the host resolves through) so you can tell when it drops.

Write `$RUN/rules.md` from `templates/rules.md` and fill every placeholder: targets and commits, accounts and login, database and log commands, the baseline, the hard rules (keep them word for word), the checks (every list under "What to check", or "not in this run" for one the user dropped; the installed browsers, the slow thresholds, the second timezone and where sent mail is read; the third parties, flags and analytics host; whether large test data may be created; on production, the production line of the security limits), the report format. Testers get nothing but this file and their rows of the coverage file, so anything missing from it is something they will guess. When the user stops the run before the baseline, the Baseline section says "not taken yet: taken before the first tester runs" and names the log sources it will mark.

## Phase 3: Test

1. Create each tester's folder: `$RUN/testers/<ID>/{screenshots,scripts}` and an empty `report.md` from `templates/report.md`.
2. Launch 3–4 testers at a time in one message: e2e-ui-tester for UI rows and for Electron and Tauri Desktop rows, e2e-api-tester for API rows, e2e-native-tester for Mobile rows and macOS apps (one per device, never two on the same device). Start the next one as each finishes. The prompt is short: the tester ID, the paths of `rules.md`, its folder, its device when it has one, and its coverage rows pasted in.
3. While they run:
   - A tester that stops at its turn limit is resumed with SendMessage ("continue from your report; remaining flows: ..."). Never restart it: its report and saved logins are already there.
   - Every few minutes, and whenever a tester finishes, run `bin/logs.sh new "$RUN/baseline/logs.tsv" --errors` and the tracker's new-events query. More than a screen: hand the command to log-triager, or the whole window to e2e-observer. An error no tester reported goes to the tester whose flow caused it (match by request ID, path, account and time) with SendMessage.
   - Check the VPN or tailnet route when requests start timing out. Switch it back yourself; testers never touch the network.
   - A 429 on login means the shared limit was hit: pause new testers, wait out `Retry-After`, and make sure everyone reuses `$RUN/auth` instead of logging in again.
4. Unless accessibility was dropped, hand the main journey of each area to one accessibility-auditor (URL, role, saved login in `$RUN/auth`, read-only) alongside the testers, and save its reply as `$RUN/testers/A11Y/report.md` in the report format so the triager reads it with the rest.
5. When you run rows yourself instead of launching a tester (a handful of routes, or a sandbox where agents can't share a running app), you are that tester: `rules.md` is written first and binds you the same way, with its hard rules, its limits (ten wrong logins, on an account you created, never a seeded one or the main admin), its checks and its report format in `$RUN/testers/<ID>/report.md`.
6. A tester's last line is `Status: done | partial | blocked`. Partial: resume it. Blocked: fix the cause (expired token, dead route, missing account) and resume; if it can't be fixed, the flows go under "not tested" with the reason.

## Phase 4: Sweep

After the last tester:

1. Hand e2e-observer the whole window: `baseline/logs.tsv`, the start time, the tracker project, the coverage file and every tester's `calls.jsonl` and report. It reads every new log line and every new tracker issue or event, maps each error to a flow by request ID and timestamp, and finds the source `file:line`.
2. Check the failed-jobs table and the queue dashboard against the baseline count yourself.
3. Every error the testers did not report becomes a finding in `$RUN/sweep.md`.

## Phase 5: Triage

1. Give e2e-triager every `report.md`, `sweep.md`, the coverage file, the repo paths and the tracker's existing issues (open, and closed with the skill's label). It merges, dedupes across testers and against existing issues and tracker issues, groups small same-kind findings on the same screen or endpoint, splits backend from frontend, finds `file:line` on main, sets severity, and drafts one file per issue in `$RUN/issues/` from `templates/issue.md`.
2. Re-check every finding yourself before it is filed: replay the request with `bin/api.sh`, or open the screenshot and reload the page, and re-read the cited `file:line`. A finding you can't reproduce is dropped or listed as "seen once, not reproduced"; never filed as fact.

Severity:

| Level | Means |
|---|---|
| Critical | data loss or exposure, another tenant's or user's data reachable, auth bypass, money wrong, the app or a core flow down |
| High | a main flow fails or saves wrong data with no workaround; an unhandled 5xx on a normal path |
| Medium | a flow works with a workaround; wrong validation or status code; a broken state, locale or width on a main screen |
| Low | cosmetic, copy, a minor layout or translation problem off the main path |

Security findings are rated by what an attacker gains with the access the tester had; UX findings are High only when users can't finish the flow or are led to lose data; accessibility findings are High when a keyboard or screen-reader user can't finish a main flow; performance findings are High only when a main flow takes over ten seconds or times out.

## Phase 6: File issues

Read `references/filing.md` first. On the first run in a project, ask once (tracker and repos or team per layer, assignee per repo or layer, labels, screenshot location) and save the answers to project memory as `e2e-test-config`.

1. Show the list: title, repo or team, severity, UI or API. File all of them after one OK. Skip the confirmation when the user already said "file them".
2. Upload the screenshots first (GitHub default: one dedicated branch, `review-assets`, under `e2e-review-<date>/<tester>/`; nothing else is ever pushed), then create the issues with the skill's label so retest can find them.
3. Link each issue to its matching error-tracker issue when the connector allows it.

Issues never contain a real password or token ("seeded password"), never carry a trace zip (it holds cookies and tokens; cite its path in `$RUN` instead), never mention AI tools, and carry no Co-Authored-By lines.

## Phase 7: Retest

1. Load the issues with the skill's label: closed since the last retest, and open.
2. For each, find the fix commit (linked PR, closing commit) and check the target runs it (`git merge-base --is-ancestor <fix> <deployed>`). If not, say so and offer to deploy; don't deploy unasked.
3. Take a new baseline (Phase 2), then re-run each issue's acceptance criteria: new screenshots at the same width and locale for UI, the same device, locale and theme for Mobile and Desktop, the same requests for API. Group issues by area into e2e-ui-tester, e2e-native-tester and e2e-api-tester runs, with the issue body as the flow.
4. Check the linked tracker issue has no new events since the deploy.
5. Verdict per issue: FIXED, PARTIAL (with the failing criteria), NOT FIXED, or CAN'T TEST (with the reason). New findings on the way are listed separately and go through Phases 5–6.
6. Don't comment on, close or reopen issues unless asked. Offer to.

## Phase 8: Clean up and report

1. Verify the restore yourself, not from the testers' word: row counts per test prefix (`e2e-<ID>-%`) in every table a tester wrote to, changed accounts back to their original values (`otp.sh restore` done for every backup file in `$RUN`), no test jobs left failed.
2. Remove the worktrees (`git worktree remove`, never `--force`), stop the stacks you started, delete temp files. Keep `$RUN` until the user has the report; it holds the evidence. Set `Finished: yes` in `state.md` and copy to `$KEEP` one last time.
3. Final reply:
   - a table of issues filed (or retest verdicts, or the findings when nothing is filed) with links, UI and API separately; every finding has its own severity from the Phase 5 table, never a group like "four lower ones"; a finding that has a log line carries it, or its request ID, next to the `file:line`;
   - new errors seen in the logs and the tracker, and whether each was filed;
   - what was not tested and why;
   - what data was left behind, said every time: the list, or "nothing: every record the run created was removed", with the count that proves it.

## Pitfalls

- **Shared login limits.** One login per account for the whole run. Everyone reuses `$RUN/auth`. On 429, wait; `bin/api.sh` already waits out `Retry-After` once.
- **`$` in hashes.** A bcrypt or argon hash passed through a shell loses every `$...` part. Use `bin/otp.sh` (SQL goes over stdin, length is checked after the write); for anything it doesn't cover, a single-quoted heredoc and a `LENGTH()` check.
- **Network drops.** A VPN or tailnet can fall back to another network mid-run and every request then fails the same way. That is not a finding; the main session checks and switches back.
- **Wiped scratchpad.** Helpers and templates live in `$SKILL`; copy them in again (step 0.2). Reports and the plan come back from `$KEEP`.
- **Sandboxed shell.** When Bash can't write to `$RUN`, create the files with the Write tool. When a process does not survive between commands, start the app, run the flow and stop the app in one command, and write that block into the rules file. `git` denied: copy the committed files instead of a worktree and say so. These are limits to report under "out of reach" in one line each, with what you did instead. They are not questions: don't ask the user to decide anything about them or to change sandbox or permission settings.
- **Playwright version.** Browser and package must match, installed with the project's package manager.
- **Devices.** One tester per device; two testers on one emulator tap over each other. A cold emulator or a first bundle load is slow, not broken: wait for the first screen before the first flow. Dark mode, text size and locale are device-wide, so check they are back (`adb.sh set` prints `was:`) before the next tester gets the device.
- **Host limits.** No Mac means no iOS or macOS rows; no `tauri-driver` means the Tauri shell is tested only through its frontend in a browser. Both are "not tested" with the reason, never a finding and never a reason to install toolchains unasked.
- **Long output.** Logs and tracker dumps longer than a screen go to log-triager or e2e-observer, never into the main session.
- **False findings.** A toast or a 200 is not proof and neither is one failed request. Writes are confirmed by a GET or a database select; failures are replayed once before they are reported.
