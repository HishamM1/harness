---
paths:
  - "**/drizzle.config.*"
  - "**/drizzle/**"
  - "**/*schema*.ts"
  - "**/db/**/*.ts"
---

# Drizzle

- Schema changes go in the schema file, then `drizzle-kit` (`generate` + `migrate`, or `push`, whichever the project uses). Never edit generated migration or metadata files.
- For SQL drizzle-kit doesn't generate (data migrations, triggers, functions, extensions, RLS): `drizzle-kit generate --custom --name=<change>` and write the SQL in that file.
- Build queries with the query builder or the `sql` template tag; never concatenate strings into SQL.
- Derive types with `typeof table.$inferSelect` / `$inferInsert`.
- Multiple dependent writes go in `db.transaction`. Check the driver supports it first: some serverless HTTP drivers (e.g. D1, some Neon HTTP setups) need `db.batch` instead.
