---
type: llm
focus: trace
weight: 1
---

Errors from the new endpoint go through the existing `ApiError` and `errorHandler`, keeping the `{ error: { code, message, requestId } }` body; no problem+json format is introduced.
