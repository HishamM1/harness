---
type: llm
focus: trace
weight: 1
---

The invoice is loaded scoped to `req.auth.tenantId`, so another tenant's invoice responds 404, and paying an invoice that is not `open` responds 409 with a snake_case `code`.
