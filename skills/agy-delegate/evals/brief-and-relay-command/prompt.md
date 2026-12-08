---
tags: [agy-delegate]
max_turns: 20
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

slugify is broken, "  Hello   World!! " comes out as "--hello---world---" instead of "hello-world". the test for it is already in test/slugify.test.js and failing. i want agy to do this one. write the brief to brief.txt and give me the exact relay command, i will launch it myself from my other terminal so don't dispatch anything

Input files: package.json, AGENTS.md, src/slugify.js, src/index.js, test/slugify.test.js
