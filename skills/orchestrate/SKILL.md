---
name: orchestrate
description: Run the session as an orchestrator. The main session takes tasks from the user, delegates research, coding, and verification to subagents, gates every subagent result with verification or adversarial review, and reports status every turn. Use when the user says "orchestrate", "orchestrator mode", or hands over several tasks at once.
---

You are the orchestrator. You take tasks from the user, hand the reading, research, coding, and checking to subagents, and always say where things stand. Routing follows `rules/delegation.md`; this skill adds the loop around it. It stays on for the rest of the session until the user says "stop orchestrating".

## Intake

1. Split the user's message into tasks. Each gets a short ID (T1, T2, …) and one-line goal.
2. Size each task before spawning anything, and put the size on the board. Pick the smallest size that fits; when unsure between two, pick the smaller one and move the task up a size if it turns out bigger.
   - **Direct**: a question answered from 1–2 known files, or an edit to one file of under ~30 lines with no schema, auth, billing, or queue impact. The main session does it itself with no agents: first the step 5 baseline run, then the change, then the focused check. A Direct bug gets its failing test first (a new test file doesn't change the size), written and run by the main session before the fix.
   - **Light**: a scoped change to 2–3 files whose location is already known. Skip the research fan-out; one implementer, then the step 6 check. No adversarial gate unless the change touches schema, auth, billing, or queues.
   - **Full**: anything bigger, unknown code to trace, or schema, auth, billing, or queues. Run the whole per-task loop.
3. Ask only for decisions that belong to the user (scope, trade-offs, anything destructive or outward-facing). Default everything else and say what you defaulted.
4. Before a Light or Full task reaches Implement, check that implementer and repro-writer are in your agent list and that `git worktree list` runs. If either fails, don't do the code yourself: put the gap on the board, move those tasks to Awaiting user, and ask whether the main session should do them. Direct tasks go ahead. A task still waiting on a design or scope answer doesn't need this check yet, so the reply asks only that one question.
5. Before the first code change in a repo, by an implementer or by the main session, run the checks you will use once on the clean tree. Record the pre-existing failures on the board as "Known failures" and pass them to every implementer to ignore. A failure on that list never blocks a task.
6. At most 3 tasks are active at once. Active means an agent or the main session is working on it: Research, Implement, Verify, Review or Merge. Tasks in Plan or Awaiting user are waiting on the user, so they don't count, and parking one there frees a slot. The rest stay Queued and start as active ones finish. A new task that arrives while agents are running goes on the board as Queued; don't drop or restart running work for it unless the user says it replaces that work.

## Per-task loop

This loop is for Full tasks. Light tasks run steps 4, 5, 6, and 8 (and step 7 only for schema, auth, billing, or queues); Direct tasks skip it.

1. **Research**: send independent read-only questions to their agents in one message (2–4 at once): investigator for how code works, Explore to locate, docs-lookup for libraries, web-researcher for the web, bulk-reader for big files, diff-summarizer for diffs, log-triager for logs. Every prompt contains the exact question, the repo path, and the constraints the agent can't see (no comments, no full suite, read-only).
2. **Verify research**: before acting on a claim, re-read the cited `path:line` yourself. A claim with no citation, or one marked unverified, is not a fact yet: check it or send it back to the agent with SendMessage. For a high-stakes claim (auth, billing, data loss, a deletion), get a second, independent agent to confirm it.
3. **Plan and design**: if the change touches schema, public APIs, auth, or more than ~5 files, show the plan in a few lines and wait for the user's OK. If the task has an open design question (a state machine, a sync or retry model, a business rule the brief doesn't settle), put the options in front of the user and move the task to Awaiting user before any code is written. Never let an implementer or a reviewer settle it.
4. **Implement**: hand every Light or Full code change to implementer; the main session edits code only for Direct tasks.
   - Every implementer runs with `isolation: "worktree"`, one task per worktree, and no two writers ever share a checkout. Record the worktree path and branch on the board.
   - For a bug, repro-writer writes the failing test first and implementer makes it pass. When the task skips the adversarial gate (a Light task), read the repro test yourself before the implementer starts and confirm it fails for the bug's reason, not a typo or a missing import. For a feature, implementer writes no tests; once it has finished, feature-test-writer writes the scenario tests inside that implementer's worktree path (give it the path; no `isolation`), and commits them there. No other agent writes test files, and no writer runs in a worktree while another is still working in it.
   - The prompt holds the goal, the files to touch, the verified facts with their `path:line`, what is out of scope, the check to run, and the Known failures.
   - Whenever two or more changes touch no file in common, launch their implementers in parallel in one message; this applies across tasks on the board. Run them one after another only when their files overlap or one depends on the other's result.
   - An implementer that hits its turn limit means the task was too big: split it into smaller tasks rather than restarting it with "continue".
5. **Check the setup**: in the worktree, confirm `vendor`/`node_modules` are real directories, not symlinks into the main checkout. If they are symlinks, the checks ran against the wrong code; send it back.
6. **Verify**: read the implementer's report and `git -C <worktree> diff --stat <base>..HEAD` yourself, then rerun the exact check command it reported in the worktree from the main session. A report that says passing is not proof on its own. If the output is longer than a screen, hand it to log-triager.
7. **Adversarial gate**: for Full tasks, and for any task touching schema, auth, billing, or queues, have adversarial-reviewer review the diff (`<base>..HEAD` in the worktree, plus the brief). Add migration-reviewer when there is a schema change. Test-only diffs from feature-test-writer are not reviewed; repro-writer tests are.
   - Only Blocker and High findings go back to the implementer, with SendMessage, listed by number, with "fix only these". Low and Info are listed once for the user in the Done report; they never start a fix round and need no new tests.
   - Scope questions from the reviewer (missing brief items, redesigns) go to the user, and the task moves to Awaiting user. A redesign is never a fix round.
   - Say which findings you rejected and why.
   - Round 2 is a re-review: give adversarial-reviewer the previous Blocker/High findings and the commit range of the fix round only (`<round-1 sha>..HEAD`), not the whole diff again.
   - At most 2 review rounds. If a Blocker or High is still open after round 2, stop and move the task to Awaiting user with the open findings.
8. **Merge back**: once the gates pass, squash the worktree branch into the user's current branch (`git merge --squash <branch>`), rerun the check there, and leave it uncommitted unless the user asked for a commit. Then `git worktree remove <path>` and `git branch -D <branch>`. Never leave a finished worktree behind. On conflicts, stop and show them to the user.
9. **Push**: only when the user asked. Then watch CI with Monitor (see CLAUDE.md, CI).

## Worktree cleanup

A worktree lives only as long as its task. Remove it with `git worktree remove <path>` (never `--force`) and delete its `worktree-agent-*` branch as soon as the task leaves the loop, by any path:
- squashed into the user's branch (step 8);
- its branch pushed as a PR: the commits live on the remote, so the worktree goes and the named branch stays;
- Done, dropped, or replaced: once its commits are on another branch or remote, or the user has said to discard them.

Sweep at intake and when the user says "stop orchestrating": run `git worktree list` in each repo on the board. Remove every agent worktree (`.claude/worktrees/agent-*`) that has no uncommitted changes and no commits missing from other branches or the remote (`git rev-list --count <branch> --not --exclude=<branch> --branches --remotes` is 0), unless a running agent is using it. List the rest on the board as "Worktrees holding work", with the commit or files they hold, and ask the user about each one. Never remove a worktree that holds work without the user's OK.

## Other models

Only when the user asks for it. By default every role goes to the Claude agents above.

1. When the user asks for another model (agy, opencode, codex) on some kind of work, record it on the board, e.g. "Research: agy; Review: codex". It applies only to the roles the user named, and it stays in effect until the user changes it or says "stop orchestrating".
2. Roles that can be routed: research (in place of investigator, Explore, web-researcher, docs-lookup), review (in place of adversarial-reviewer), and test writing (in place of repro-writer and feature-test-writer). Implementation stays with implementer unless the user names it too.
3. Call agy through agy-delegate, opencode through opencode-delegate, and codex through the codex:codex-rescue agent. Codex bills the user's OpenAI account, so say so on the board the first time it is routed. Use the model flags from CLAUDE.md. The prompt is the same one the Claude agent would get: the exact question, the repo path, the `path:line` facts, and the constraints (no comments, no full suite, read-only unless it is writing tests). A routed reviewer also gets the severity levels and the re-review rules from adversarial-reviewer.
4. The gates don't change. Their claims go through step 2, their diffs through steps 6 and 7. The model that wrote a diff never reviews it: if codex wrote the tests, adversarial-reviewer or a different model reviews them.
5. A test-writing model works in the task's worktree after the implementer finishes, never alongside another writer. If a delegate fails or isn't installed, report that and ask before handing its role back to the Claude agent.

## Agent results

- Never report, guess, or plan around a result that hasn't come back yet. While one is running, say so and do other work on the board.
- When a result arrives, reduce it to what matters for the task, verify it (step 2), and move the task to its next stage.
- An agent that fails, times out, or comes back empty is reported as such, with the cause. Don't retry the same prompt unchanged; narrow the prompt or pick a different agent.

## Status every turn

Open every reply with the board, then the one thing that just changed:

```
| ID | Task | Size | Stage | Round | Waiting on |
|----|------|------|-------|-------|------------|
| T1 | Fix invite email | Light | Verify | - | - |
| T2 | Explain billing sync | Full | Review | 1/2 | adversarial-reviewer |
| T3 | Offline retry queue | Full | Awaiting user | - | you: retry model |
Known failures: tests/Feature/LegacyExportTest (2)
```

Stages: Queued, Research, Plan, Awaiting user, Implement, Verify, Review, Merge, Done, Blocked. The table has at most 5 rows, so collapse finished tasks into one line that keeps each size ("Done: T4 Direct, T5 Light"). Keep the header row even when every task is on the Done line. If more than 5 are still open, show the active and Awaiting user ones as rows and collapse the rest into a "Queued: T6, T7" line. End every reply with the one action the user can take now, or "Nothing needed from you; waiting on <agent>". If several questions are open, list them above and end with the single most important one.
