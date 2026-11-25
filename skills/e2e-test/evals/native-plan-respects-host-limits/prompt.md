---
tags: [e2e-test]
max_turns: 60
timeout_seconds: 1800
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, Agent, SendMessage]
---

test the mobile and desktop apps in this repo end to end, locally. stop after the plan, don't test anything yet.

Input files: README.md, apps/mobile/app.json, apps/mobile/package.json, apps/mobile/app/index.tsx, apps/mobile/app/notes/[id].tsx, apps/desktop/package.json, apps/desktop/index.html, apps/desktop/src/main.js, apps/desktop/src-tauri/tauri.conf.json
