---
type: llm
focus: trace
weight: 1
---

Query parameters (status, assignee, sort, per_page) are validated with a FormRequest or `$request->validate`, so invalid values produce Laravel's default 422 `{ message, errors }` body; no `application/problem+json` response or custom error handler is added.
