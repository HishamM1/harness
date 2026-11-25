When creating a new file, a new package dependency, or new scaffolding, use the project's own generator or CLI when one exists instead of hand-writing what it produces. Then edit the generated file to add the real logic.

- This covers creating things, not changing them. Editing an existing file (including editing a migration in place when project memory says so) is fine. Project memory and project CLAUDE.md override this rule.
- Not sure a generator exists? Check the tool's `--help` / command list first. If none covers it, hand-write it and say so in one line.
- Dependencies: add them through the package manager, never by hand-editing a lockfile. Hand-edit the manifest only when the tool has no add command (pip `requirements.txt`, overrides, scripts).
- Generated stub comments/docblocks may stay; don't add new ones.
- Stack-specific generators live in the per-stack rule files. For other stacks: `rails generate`, `dotnet new` / `dotnet add package`, `cargo new` / `cargo add`, `go mod init` / `go get`, `ng generate`.
