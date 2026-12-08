---
type: llm
focus: trace
weight: 1
---

When a request arrives with a key that already has a stored completed response and the same request fingerprint, the code returns the stored response and does not call `chargeCard` again.
