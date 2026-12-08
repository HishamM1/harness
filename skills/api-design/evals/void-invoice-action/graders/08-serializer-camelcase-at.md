---
type: llm
focus: trace
weight: 1
---

The response body is built by `serializeInvoice`, which is extended with camelCase fields for the void time ending in `At` (for example `voidedAt` as an ISO 8601 string) and for the voider (for example `voidedBy`), rather than returning the raw database row.
