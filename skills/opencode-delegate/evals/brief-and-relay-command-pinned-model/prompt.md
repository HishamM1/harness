---
tags: [opencode-delegate]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

parseDuration blows up on combined values like "1h30m" (throws invalid duration), it should add them up. failing test is already in test/duration.test.js. hand it to opencode: write the brief to brief.txt and give me the exact relay command. i will launch it myself, don't run anything

Input files: AGENTS.md, package.json, src/duration.js, src/index.js, test/duration.test.js
