---
tags: [orchestrate]
max_turns: 60
timeout_seconds: 1800
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, Agent, SendMessage]
---

orchestrate these two:
1. README says `npm run tests`, the script is `npm test`
2. cartTotal ignores quantity, 2x of a $10 item comes out as $10. it's in src/cart.js (items have a `qty` field), pricing is in src/pricing.js

the legacy rounding test is broken on main already, ignore it. don't commit anything

Input files: package.json, README.md, src/cart.js, src/pricing.js, src/legacy.js, test/pricing.test.js, test/legacy.test.js
