---
type: llm
focus: trace
weight: 1
---

The new route is `POST /invoices/:id/void` (an action sub-path on the invoice), not a PATCH or PUT that sets `status` to `void` and not a verb path such as `/voidInvoice`.
