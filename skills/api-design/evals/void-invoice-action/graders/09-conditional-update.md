---
type: llm
focus: trace
weight: 1
---

The UPDATE that voids the invoice includes `status = 'open'` (or an equivalent condition or row lock) in the same statement or transaction, so two concurrent void or pay requests cannot both succeed.
