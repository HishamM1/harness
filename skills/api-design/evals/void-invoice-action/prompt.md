---
tags: [api-design]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

need an endpoint to void an invoice. only open invoices can be voided, paid ones obviously can't. also store who voided it and when so support can see it. node_modules isn't installed, don't bother running anything

Input files: package.json, src/app.js, src/db.js, src/lib/errors.js, src/lib/tokens.js, src/middleware/auth.js, src/middleware/requestId.js, src/routes/invoices.js, src/serializers/invoice.js, migrations/001_create_invoices.sql
