---
type: llm
focus: trace
weight: 1
---

The key is claimed with an INSERT that relies on the unique constraint (for example `INSERT ... ON CONFLICT` or catching the unique violation), not by a SELECT that checks for the key followed by a separate INSERT.
