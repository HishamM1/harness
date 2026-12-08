---
tags: [ux]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill]
---

can you review the ux of the household members screen? app/(tabs)/household/members.tsx. only the owner can remove people, the api returns 403 for everyone else. app isn't running right now

Input files: package.json, app/(tabs)/household/members.tsx, src/api/household.ts, src/api/client.ts
