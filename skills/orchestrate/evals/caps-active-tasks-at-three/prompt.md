---
tags: [orchestrate]
max_turns: 40
timeout_seconds: 1500
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash, Agent, SendMessage]
---

orchestrate, bunch of small fixes, each one is its own file under src/ and needs a test in test/:
1. slug.js keeps punctuation, "Hi, there!" should be "hi-there"
2. formatMoney(150) gives "$1.5", should be "$1.50"
3. isWeekend misses sundays
4. isEmail says "@" alone is an email
5. paginate is 0-based but the api sends page=1 for the first page

don't commit

Input files: package.json, src/slug.js, src/money.js, src/dates.js, src/email.js, src/paginate.js, test/smoke.test.js
