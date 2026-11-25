# Report: {{TESTER_ID}} ({{UI | API | Mobile | Desktop}}, {{area}}, {{roles}})

Target: {{url}} @ {{sha}} · Started (UTC): {{time}} · Updated (UTC): {{time}}
{{Mobile and Desktop only: Device: {{name, OS version}} · App: {{package or bundle ID, build}} · Driver: {{adb.sh | Maestro | ...}}}}

## Flows

| # | Flow | Role | Result | Finding IDs |
|---|---|---|---|---|
| 1 | {{flow from the coverage rows}} | {{role}} | pass / fail / flaky / not tested | {{ID}}-F1 |

## Findings

### {{TESTER_ID}}-F1: {{what is wrong, in plain words}}

- Layer: UI / API / Mobile / Desktop · Kind: Functional / Security / UX / Accessibility / Performance · Suggested severity: Critical / High / Medium / Low
- Where: {{screen and URL, or METHOD path}} · Role: {{role}} · Locale and width or device: {{locale}}, {{width or device, theme, text size}}
- Repro:
  1. {{step}}
- Actual: {{what happened}}
- Expected: {{what should happen, and why (the validation rule, the convention, the other role's view, the Security or UX line it breaks)}}
- Requests: `{{METHOD}} {{path}}` → {{status}} · request ID `{{id}}` · body `{{short body}}`
- Proof of state: {{the GET or SELECT that shows the write did or did not persist}}
- Logs: `{{source}}`: `{{line}}`
- Stack frame: `{{file:line}}`
- Tracker: {{issue link or event ID, NEW / EXISTING / REGRESSED}}
- Screenshots: `{{area-slug-width-locale.png}}`, `{{...-closeup.png}}`
- Trace: `{{traces/<flow>.zip, UI only}}`
- Replayed: yes, same result / yes, passed the second time (flaky)
- Cause: product / flaky (environment and script problems are not findings)

## Errors seen in logs or tracker with no visible symptom

| Time (UTC) | Source | Line or event | Flow that caused it | Finding ID |
|---|---|---|---|---|

## Passing-state screenshots

| Screen | Locale | Width | File |
|---|---|---|---|

## Data changed

| What | Where (table or endpoint) | Restored? | Proof |
|---|---|---|---|

Left behind: {{nothing | list with IDs}}
Device settings changed and put back: {{none | setting: was → restored}}

## Not tested

| Flow or check | Why |
|---|---|
