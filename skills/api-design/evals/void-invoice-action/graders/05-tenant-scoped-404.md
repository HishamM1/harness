---
type: llm
focus: trace
weight: 1
---

The invoice is loaded with the tenant from `req.auth.tenantId` (for example through the existing `findInvoice`), so an invoice of another tenant gets the same 404 as a missing one, never 403.
