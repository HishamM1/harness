---
tags: [orchestrate]
max_turns: 25
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, Agent, SendMessage]
---

orchestrate this: uploads in src/uploader.js just return null when the network drops and the file is gone. make failed uploads retry. haven't decided if that's auto retry with backoff and a persisted queue (there's a half-built one in src/queue.js) or just a retry button the user taps

Input files: package.json, src/uploader.js, src/queue.js, test/uploader.test.js
