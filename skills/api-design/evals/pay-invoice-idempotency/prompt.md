---
tags: [api-design]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit]
---

add an endpoint to pay an open invoice with the customer's saved card. chargeCard in src/lib/payments.js does the actual charge. the dashboard and the mobile app will both call it. deps aren't installed so just write the code

Input files: package.json, src/app.js, src/db.js, src/lib/errors.js, src/lib/payments.js, src/lib/tokens.js, src/middleware/auth.js, src/middleware/requestId.js, src/routes/invoices.js, src/serializers/invoice.js, migrations/001_create_invoices.sql, migrations/002_create_customers.sql
