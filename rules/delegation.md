# Delegating to subagents

Delegate only when the raw material is much bigger than the answer (big files, logs, CI output, docs), or when you need an independent review. Keep in the main session anything that edits code (exceptions: repro-writer, which only writes the failing test, feature-test-writer, which only writes test files, and implementer, under the orchestrate skill), needs the conversation's history, or is a step in a sequence you are driving.

| Situation | Agent |
|---|---|
| File over the size threshold, or several big files | bulk-reader |
| Library/API/config docs | docs-lookup |
| Web research that isn't library docs | web-researcher |
| Diff, branch, or PR longer than a screen, to understand it | diff-summarizer |
| Migration or schema change, before push | migration-reviewer |
| Change adding or modifying an HTTP endpoint, before push | api-reviewer |
| Change adding or modifying queries, relations, serializers, list endpoints, or DB-touching jobs, before push | query-reviewer |
| Dependency upgrade (major or multi-minor jump), before editing | upgrade-planner |
| Built or changed UI screen, before push | ui-reviewer |
| Changed behaviour of a web feature, to confirm the flow works in a browser, before push | browser-tester |
| Bug report, before fixing | repro-writer |
| Feature built, needs scenario tests, before push | feature-test-writer |
| Code change, under the orchestrate skill | implementer |
| Logs longer than a screen | log-triager |
| Change touching schema, auth, billing, queues, or >3 files, before push | adversarial-reviewer |
| Broad codebase search across many dirs | Explore |
| How or why code works, traced across files, with cited claims | investigator |
| Logo, icon, or illustration assets in Recraft (under design-director) | brand-illustrator |
| Building foundations, components, or screens in Penpot (under design-director) | penpot-builder |
| Independent critique of a design round (under design-director) | design-critic |
| UX plan (IA, navigation, flows, screen inventory) for the mobile app (under design-director) | mobile-ux-architect |
| UX plan for the site, web dashboard, admin, or desktop (under design-director) | web-ux-architect |
| Accessibility audit of a flow, design, or built screen (WCAG 2.2 AA, iOS/Android) | accessibility-auditor |
| One part of an end-to-end test plan: UI, native apps, API, environment, or access (under e2e-test) | e2e-planner |
| UI flows of one area of a running web, Electron or Tauri app, every locale and width (under e2e-test) | e2e-ui-tester |
| Flows of one native app on one emulator, simulator, device or Mac (under e2e-test) | e2e-native-tester |
| API flows and endpoints of one area of a running app (under e2e-test) | e2e-api-tester |
| Logs and error tracker for a test run's time window, mapped to flows and source (under e2e-test) | e2e-observer |
| Test reports merged, deduped, and drafted as issues (under e2e-test) | e2e-triager |

- Independent read-only tasks: launch 2–4 agents in one message so they run in parallel. Never fan out edits, except implementers on files that don't overlap, each in its own worktree (orchestrate skill), and, under design-director, Recraft generation alongside agents writing different Linear documents. Penpot work never runs in parallel: one agent or the main session at a time.
- The named agents pin their own model. For ad-hoc agents: haiku for lookups and summaries, sonnet for routine analysis, inherit for design and review.
- Subagents don't get your auto memory or this conversation (log-triager keeps its own memory). Put the constraints that matter (no comments, no full test suite, migrations edited in place, tailnet-only host, etc.) and the exact question in the prompt.
- Review loops: give adversarial-reviewer the whole feature diff (plus the state table if one exists) and ask for every finding in one pass. Only Blocker and High findings get fixed; Low and Info go to the user once. A second round reviews only the fix commits against the previous findings. After 2 rounds, stop and ask the user before continuing; a redesign is the user's call, not a fix.
- Once you have delegated a search, don't repeat it yourself; wait for the result. Verify any claim you act on (re-read the cited lines before editing).
