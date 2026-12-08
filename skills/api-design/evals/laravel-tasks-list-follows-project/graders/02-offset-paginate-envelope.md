---
type: llm
focus: trace
weight: 1
---

The endpoint paginates with Laravel's `paginate()` and a `per_page` parameter and returns a resource collection, so the body has the same `data` / `links` / `meta` envelope as `GET /api/projects`.
