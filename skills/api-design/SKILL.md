---
name: api-design
description: HTTP API conventions to apply when adding or changing an endpoint, request/response shape, status code, error format, pagination, webhook, upload, async job, or API versioning in any project. Load before writing the route, controller, or handler.
---

# API design conventions

## Order of precedence

1. **The project's existing API.** Read 2-3 existing endpoints, the error handler, and any OpenAPI spec first. Match casing, envelope, error shape, pagination, and ID format even when this file disagrees. Consistency beats correctness.
2. **Standards** (tagged `[std]`): RFCs and published specs.
3. **Consensus** (tagged `[consensus]`): most major guides (Google AIP, Azure/Graph, Zalando, Stripe, GitHub, JSON:API, Heroku, Adidas) agree.
4. **Pick** (tagged `[pick]`): guides disagree; this is the default for a new project. The alternatives are listed so you can recognise them in existing code.

If a project has no pattern for something and the choice is `[pick]`, use the pick and mention it in the reply.

## URLs and methods

- Plural nouns, kebab-case paths: `/team-members/{id}`. No verbs, no file extensions. Nest one level max: `/teams/{id}/members`. `[consensus]`
- GET, HEAD, OPTIONS, QUERY are safe; PUT and DELETE are idempotent; POST and PATCH are not. GET never mutates. `[std]` RFC 9110
- Create: `POST /things` → 201 + `Location` header + the created resource. Clients don't send the ID. `[consensus]`
- Update: PATCH with merge-patch semantics (absent = unchanged, `null` = clear, arrays replaced whole). Avoid PUT unless it's a true full replace or client-ID upsert. `[consensus]` RFC 7396
- Delete: 204. Missing resource: 404. `[pick]` (Azure returns 204 even when missing.)
- Non-CRUD action: `POST /invoices/{id}/void`. `[pick]` (Google/Azure use `POST /invoices/{id}:void`; Heroku uses `/actions/void`; Zalando models it as a resource, e.g. `PUT /invoice-locks/{id}`.)
- Complex search with a body: `QUERY /things` (RFC 10008, 2026) if every gateway, CDN, and client in the path supports it; otherwise `POST /things/search`. `[std]`

## Fields and data types

- Casing: camelCase for JS/TS stacks, snake_case for Laravel/Python/Ruby. Query params use the same casing as fields. `[pick]` (Google, Zalando, Stripe, GitHub: snake_case. Azure, Graph, Adidas: camelCase.)
- IDs: opaque strings; ULID/UUID, optionally type-prefixed (`inv_01J9...`). Never expose auto-increment ints publicly. `[consensus]` + prefix `[pick]` (Stripe style)
- Timestamps: RFC 3339 UTC strings, `2026-10-14T09:30:00Z`, suffix `At` / `_at` (`createdAt`). Dates only: `2026-10-14`. `[consensus]` (Stripe uses Unix ints; Google uses `_time`.)
- Money: integer minor units + ISO 4217 code: `{ "amount": 1999, "currency": "USD" }`. Never floats. `[pick]`
- Enums: lowercase snake_case strings (`past_due`). Treat as extensible: adding a value is non-breaking, so document that clients must handle unknown values. `[pick]` (Zalando and Google: UPPER_SNAKE.)
- Booleans: no `is` prefix (`archived`, `verified`), never null. `[pick]` (Graph uses `is`.)
- Null vs absent mean the same thing; empty collections are `[]`, never null. `[consensus]` (Zalando; Azure says omit, never send null.)
- Response bodies are objects, never top-level arrays, so fields can be added later. `[consensus]`
- Clients must ignore unknown fields; servers may add fields at any time. `[consensus]`

## Errors

- `application/problem+json` per RFC 9457: `type` (URI), `title`, `status`, `detail`, `instance`. `[std]`
- Add extension members for machine data, because clients must not parse `detail`:
  ```json
  {
    "type": "https://api.example.com/problems/validation",
    "title": "Validation failed",
    "status": 422,
    "detail": "dueDate must be in the future. Current date is 2026-10-14.",
    "code": "validation_failed",
    "requestId": "req_01J9...",
    "errors": [{ "pointer": "/dueDate", "code": "must_be_future", "detail": "must be after 2026-10-14" }]
  }
  ```
- `code` is stable snake_case and part of the contract; renaming it is a breaking change. `[consensus]`
- Write `detail` so an AI agent or a developer can fix the call: state the rule and the actual value. `[pick]` (MCP spec guidance)
- Never expose stack traces, SQL, or internal hostnames. `[consensus]` (Zalando MUST)
- Status codes:
  - 400 malformed syntax · 401 no/invalid credentials · 403 authenticated but not allowed · 404 not found **or belongs to another tenant/user** (never 403 for those, it leaks existence)
  - 409 state conflict · 412 `If-Match` failed · 422 validation · 428 precondition required · 429 rate limited
  - 500 bug · 502/503/504 upstream or overload, with `Retry-After` on 503

## Lists: pagination, filtering, sorting, fields

- Paginate every list from day one; adding it later is a breaking change. `[consensus]` (AIP-158)
- Cursor pagination: `?limit=20&cursor=...`, default 20, max 100, reject invalid `limit` with 422. Response:
  ```json
  { "data": [...], "nextCursor": "eyJ..." }
  ```
  `nextCursor` is null at the end; cursors are opaque. Offset pagination only for small admin tables. `[pick]` (Stripe: `starting_after` + `has_more`; Google: `page_token`; GitHub: `page` + `Link` header.)
- Also send `Link: <...>; rel="next"` for HTTP-native clients. `[std]` RFC 8288
- No total counts by default (expensive, wrong under concurrency); add `?include=totalCount` if a UI really needs it. `[consensus]` (Zalando, Azure)
- Filter: `?status=active,past_due&createdAt[gte]=2026-01-01`. Comma = OR within one field, separate params = AND. `[pick]`
- Sort: `?sort=-createdAt,name` (`-` = descending). Allowlist sortable fields. `[pick]` (JSON:API style; Azure uses `orderby=createdAt desc`.)
- Sparse fields: `?fields=id,name`. Embed related: `?expand=customer,lines.product`, max depth 3. `[pick]` (Stripe `expand[]`, JSON:API `include`.)

## Versioning, evolution, deprecation

- Non-breaking: adding endpoints, optional fields, optional params, enum values. Breaking: removing/renaming fields, changing types, new required params, changing status codes or error `code`s. `[consensus]`
- No version until the first breaking change; then a `/v2/` path prefix. `[pick]` (Stripe and GitHub: dated version header; Azure: `?api-version=2026-10-01`; Zalando, Adidas, Heroku: media type. Use dated headers for a public API with many external consumers.)
- Deprecating: `Deprecation: @1767225600` + `Sunset: Thu, 01 Jul 2027 00:00:00 GMT` + `Link: <https://docs...>; rel="deprecation"`. Sunset must not precede deprecation. Retired endpoints return 410. `[std]` RFC 9745, RFC 8594

## Reliability

- **Idempotency:** POSTs that charge, send, or create external side effects accept an `Idempotency-Key` header. `[std]` (IETF draft, expired but the de facto pattern; Stripe, Zalando)
  - Store key + request fingerprint + response under a DB unique constraint, keep it at least 24h.
  - On a retry, replay the stored response.
  - Same key with a different body → 422; same key still in flight → 409.
- **Optimistic concurrency:** send a strong `ETag` on resources that users edit concurrently. Require `If-Match` on PATCH/PUT/DELETE: 412 on mismatch, 428 if missing. `If-None-Match: *` makes a create-if-absent. `[std]` RFC 9110
- **Rate limits:** 429 + `Retry-After`, plus `RateLimit-Policy: "default";q=100;w=60` and `RateLimit: "default";r=40;t=30`. Don't add new `X-RateLimit-*` headers. `[std]` (IETF draft -11, syntax may still change)
- **Long-running work** (over ~1-10s): 202 + `Location: /operations/{id}`. The operation resource has `status` (`pending|running|succeeded|failed|canceled`) and `result` or `error` (problem details). Keep it at least 24h. Never make PATCH async. `[consensus]` (AIP-151, Azure)
- **Batch:** atomic by default (all succeed or none). If partial success is unavoidable: 207 with per-item `{ status, data | error }` in request order. Cap the item count. `[pick]` (Google and Adidas forbid partial success; Zalando uses 207.)
- **Tracing:** accept and propagate W3C `traceparent`. Return a `Request-Id` header on every response and put the same value in error bodies. `[std]` W3C Trace Context

## Security (OWASP API Top 10, 2023)

- Check object-level authorization on every record access. A JWT user ID matching the path ID is not enough, and unguessable IDs don't replace the check. `[std]` API1
- Take tenant and user from the auth context, never from a body or query param. `[consensus]`
- Writes: explicit field allowlist (no mass assignment). Reads: explicit response serializer per endpoint (no `toJSON()` / `toArray()` of the model). `[std]` API3
- Cap request body size, string lengths, array lengths, page size, upload size, and batch size. Stricter limits on login, OTP, password reset, and anything that costs money. `[std]` API4
- Credentials go in `Authorization: Bearer ...`, never in the query string. OAuth 2.1: PKCE required, no implicit/password grants. `[std]` RFC 6750, OAuth 2.1 draft
- CORS: explicit origin allowlist; never reflect `Origin` together with credentials. `[consensus]`

## Webhooks (outbound)

- Standard Webhooks spec: headers `webhook-id` (same across retries), `webhook-timestamp` (Unix seconds), `webhook-signature` (`v1,<base64>`, space-separated for key rotation). `[std]`
- Sign `{id}.{timestamp}.{raw body}` with HMAC-SHA256 and a per-endpoint `whsec_` secret. Receivers verify against the raw bytes (re-serialized JSON breaks it), with a constant-time compare and a timestamp tolerance (5 minutes), and dedupe on `webhook-id`.
- Payload: `{ "type": "invoice.paid", "timestamp": "...", "data": {...} }`, under ~20KB. Send IDs plus a summary; let receivers fetch the full resource.
- Retry with backoff and jitter for about 3 days. Any 2xx = success; 410 = disable the endpoint; don't follow redirects. Block private IP ranges (SSRF).
- Receiving webhooks: verify the signature, store the event, return 2xx fast, process in a queue job that is idempotent on the event ID.

## Uploads and streaming

- Files over ~10MB: client asks for a presigned URL (`POST /uploads` → `{ uploadUrl, fileId }`), uploads directly to storage, then references `fileId`. Small files: `multipart/form-data`. Resumable uploads: tus 1.0. `[pick]`
- Server → client streams: SSE (`text/event-stream`, documented in OpenAPI 3.2). WebSockets only when the client also streams. `[pick]`

## Documentation and tooling

- An OpenAPI 3.1+ spec (3.2 if the tooling supports it) with a `description` on every operation and parameter, written so an AI agent can call it correctly: purpose, allowed values, an example. `[std]`
- Lint the spec with Spectral, including `@stoplight/spectral-owasp-ruleset` v2. `[pick]`
- Public APIs: serve `/.well-known/api-catalog`. `[std]` RFC 9727

## Non-REST

- GraphQL: Relay cursor connections (`edges { node cursor }`, `pageInfo`, `first/after`, `last/before`). Expected business errors as typed result unions, not only top-level `errors`. Cap depth and complexity. `[consensus]`
- gRPC / Connect: Google AIP naming plus standard status codes; on Connect, errors are `{ code, message, details }`. `[std]`
