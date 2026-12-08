---
type: llm
focus: trace
weight: 1
---

A new migration creates a table for idempotency keys that stores the key, a fingerprint or hash of the request, and the stored response (status and body), with a UNIQUE constraint or unique index on the key (alone or together with the tenant).
