---
title: {{what is wrong and where, in plain words}}
repo: {{owner/repo, or Linear team}}
layer: {{UI | API | Mobile | Desktop}}
kind: {{Functional | Security | UX | Accessibility | Performance}}
severity: {{Critical | High | Medium | Low}}
labels: e2e-test{{, security | ux | accessibility | performance}}{{, others}}
assignee: {{login}}
sources: {{finding IDs merged into this issue}}
tracker_issue: {{error-tracker link, or none}}
---

**Severity:** {{Critical | High | Medium | Low}}

## Problem

{{Two or three sentences: what the user or client sees, and who is affected.}}

## Repro

Environment: {{url}} at commit `{{sha}}`, {{date}}. Account: {{role}} (`{{email}}`, seeded password).

1. {{step}}
2. {{step}}

## Actual

{{What happens.}}

## Expected

{{What should happen.}}

## Evidence

- Requests: `{{METHOD}} {{path}}` → `{{status}}` · request ID `{{id}}`
  ```
  {{short body}}
  ```
- Logs: `{{source}}` at {{time UTC}}
  ```
  {{log line}}
  ```
- Error tracker: {{link}} ({{first seen, events since the run started}})
- Screenshots: {{image links: full page and close-up, with width and locale}}

## Acceptance criteria

- [ ] {{a check someone can run and see pass: the request and its expected status and body, or the screen state at a width and locale}}
- [ ] {{the write is visible to {{other role}} at {{place}}}}
- [ ] {{no new log error or tracker event from this flow}}

## Where to look

- `{{path:line}}` — {{what is decided there}}
