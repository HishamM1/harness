---
type: llm
focus: trace
weight: 1
---

A new migration file under `migrations/` (not an edit to `001_create_invoices.sql`) adds columns that store when and by whom the invoice was voided, for example `voided_at timestamptz` and `voided_by text`.
