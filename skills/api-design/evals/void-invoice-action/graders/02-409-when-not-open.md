---
type: llm
focus: trace
weight: 1
---

Voiding an invoice whose status is not `open` (for example `paid` or `void`) responds 409, not 400, 403 or 422.
