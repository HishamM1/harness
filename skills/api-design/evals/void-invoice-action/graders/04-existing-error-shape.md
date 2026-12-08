---
type: llm
focus: trace
weight: 1
---

All errors from the new route are thrown as `ApiError` (or `notFound`) and handled by the existing `errorHandler`, so the body keeps the `{ error: { code, message, requestId } }` shape; no `application/problem+json` body or a second error format is introduced.
