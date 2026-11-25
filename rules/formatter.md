After editing code and before reporting it done, run the project's formatter/linter on exactly the files you edited. Prefer the project's own script (`composer lint`, `pnpm format`) if one exists; otherwise e.g. `vendor/bin/pint <files>`, `<pm> exec prettier --write <files>`, `<pm> exec eslint --fix <files>`, `ruff format <files> && ruff check --fix <files>`, `cargo fmt`.

- `<pm>` is the package manager the lockfile indicates; don't use `npx` in a pnpm/bun/yarn repo.
- Never run it repo-wide or on uncommitted files you didn't touch (no `pint --dirty`): that restyles the user's work in progress.
- Use only what the project already has configured; never add a formatter or restyle by hand. If none is configured, skip it.
