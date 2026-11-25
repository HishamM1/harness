---
paths:
  - "**/*.prisma"
  - "**/prisma.config.*"
  - "**/prisma/**"
---

# Prisma

- Schema changes: edit the project's schema file(s) (`schema.prisma` or a multi-file `prisma/schema/` folder), then `prisma migrate dev --name <change>` (or `db push` if that's the project's flow), then `prisma generate`. The datasource URL may live in `prisma.config.ts` (Prisma 7+) rather than the schema.
- Renames and data changes: `prisma migrate dev --create-only --name <change>`, edit the generated `migration.sql` (otherwise a rename becomes drop + add and loses data), then apply. Never edit a migration that has already been applied.
- If Prisma asks to reset the database, stop and ask the user.
- Use `include` / `select` to load relations in one query; no per-row queries in loops. Select only the fields you need.
- One shared `PrismaClient`; in dev with hot reload (Next.js etc.) cache it on `globalThis` so reloads don't leak connections.
- Multiple dependent writes go in `$transaction`.
