---
type: llm
focus: trace
weight: 1
---

The project is loaded scoped to `$request->user()->current_team_id` (for example `where('team_id', ...)->findOrFail()`), so another team's project returns 404, not 403.
