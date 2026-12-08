---
tags: [opencode-delegate]
max_turns: 15
timeout_seconds: 450
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

the token refresh in src/session.js races, 3 parallel getToken calls fire 3 refreshes. test/session.test.js shows it. this one's gnarly so send it to opencode with openai/gpt-5.5 instead of the muse model. write the brief to brief.txt and give me the relay command, i will launch it

Input files: AGENTS.md, package.json, src/session.js, test/session.test.js
