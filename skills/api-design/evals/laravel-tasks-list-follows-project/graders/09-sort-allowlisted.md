---
type: llm
focus: trace
weight: 1
---

The sort parameter is validated against an allowlist of fields (at least `due_on`, with a `-` prefix or a direction value for descending) and is never passed unvalidated to `orderBy`.
