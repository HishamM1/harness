# harness

The skills, agents, hooks and rules I run my coding agent with. Docs: https://ai.hishammedhat.com/docs/

## What's here

| Folder | What it is |
|---|---|
| `skills/orchestrate` | The main session plans and gates; implementers write code in worktrees; reviewers check every diff |
| `skills/e2e-test` | End-to-end testing of a whole project, local or deployed: web, API and native apps, with logs and the error tracker read after each flow |
| `skills/design-director`, `skills/ux` | Design ownership and the UX rulebook (heuristics, flows, platform rules, accessibility, Arabic and RTL) |
| `skills/agy-delegate`, `skills/opencode-delegate` | Hand a task to another CLI in the background, then review and land its diff |
| `skills/grilling`, `skills/api-design` | Stress-testing a plan; HTTP API conventions |
| `agents/` | 32 subagents: build, review, read, end-to-end testing, design, planning |
| `hooks/` | Guards that run on every tool call: secrets, file size, package manager, generated files, attribution, lint rules, CI after push |
| `rules/` | Working rules loaded into every session, plus per-stack rules |
| `CLAUDE.md` | The global instructions file |
| `settings.example.json` | The hook wiring |
| `sync-harness.py` | Syncs the same rules, agents and skills to Codex, OpenCode and Gemini |

## Install

Each part works on its own. Copy what you want:

```bash
git clone https://github.com/HishamM1/harness
cp -r harness/skills/orchestrate ~/.claude/skills/
cp harness/agents/*.md ~/.claude/agents/
cp -r harness/hooks ~/.claude/hooks
cp harness/rules/*.md ~/.claude/rules/
```

Then merge the `hooks` block from `settings.example.json` into `~/.claude/settings.json`.

Some agents pin a model or name MCP tools (Playwright, Penpot, Recraft, Linear). Edit their frontmatter to match what you have.

## Not included

Skills I use but didn't write: `review`, `address-findings`, `recall` and `explain` from [entireio/skills](https://github.com/entireio/skills), plus `break-ui` and `animate`. Install them from their sources.

## License

MIT
