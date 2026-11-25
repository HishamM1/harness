# Coverage plan

Project: {{name}} · Mode: {{full | scoped: ... | retest}} · Target: {{local | deployed}} · Built (UTC): {{time}}

## Targets

| App | Kind | URL | Repo path | Commit running | Main ahead by |
|---|---|---|---|---|---|

## Roles and accounts

| Role | Account | Source (`path:line`) | Tenant | Login route | Notes |
|---|---|---|---|---|---|

## Coverage

One row per flow. Layer is UI, API, Mobile or Desktop. A flow that needs more than one gets a row for each. A Mobile row names its platform in Entry.

| Area | Role | Flow | Layer | Type | Entry (`route` or `METHOD path`) | Source (`path:line`) | Tester |
|---|---|---|---|---|---|---|---|
| {{billing}} | {{admin}} | {{refund a paid invoice; student sees the credit}} | {{API}} | {{journey / state change / permission / cross-role / webhook / job}} | {{POST /api/invoices/{id}/refund}} | {{path:line}} | {{A2}} |

## Testers

| ID | Kind | Area | Roles | Flows | Writes to |
|---|---|---|---|---|---|
| U1 | e2e-ui-tester | | | | |
| A1 | e2e-api-tester | | | | |
| M1 | e2e-native-tester (one device) | | | | |
| D1 | e2e-ui-tester (Electron, Tauri) or e2e-native-tester (macOS) | | | | |

## Devices and native apps

| App | Kind | Platform | Package or bundle ID | Build and install | Device (serial, UDID or "this Mac") | Driver | Tester |
|---|---|---|---|---|---|---|---|

Host can run: {{adb: yes/no · emulator images · Maestro · Xcode and simulators · idb · tauri-driver}}

## API surface not tied to a flow

| METHOD path | Auth | Permission | Validation | Tester |
|---|---|---|---|---|

## Background surface

| Kind (webhook / job / schedule / broadcast / upload) | Name | Trigger | Expected side effect | Tester |
|---|---|---|---|---|

## Third parties, flags and analytics

| Kind (payment / social login / SMS / push / map / captcha / flag / analytics event) | Name | Flow it touches | Mode or how to switch it (test or live; per-account override) | Source (`path:line`) |
|---|---|---|---|---|

## Observability

| Log source | Kind | Target | Reachable |
|---|---|---|---|

Error tracker: {{name}} · org `{{org}}` · project `{{project}}` · environment `{{env}}` · read through {{connector | sentry.sh | not reachable: why}}
Request ID header: {{header}} · Health: {{endpoints}} · Workers: {{how to check}} · Scheduler: {{how to check}}

## Database

Client: `{{command reading SQL on stdin}}` · Console: `{{command}}` · OTP storage: {{table.column, algorithm | none}}

## Out of reach

| What | Why | What was tried |
|---|---|---|
