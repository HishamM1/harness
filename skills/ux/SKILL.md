---
name: ux
description: The UX reference library and workflows - heuristics and laws, IA and navigation, user flows and their states, interaction patterns (forms, lists, onboarding, auth, notifications, permissions, paywalls, settings, collaboration, offline), UX writing, iOS/Android/web platform rules, WCAG 2.2 accessibility, Arabic and RTL, Middle East markets, AI and voice features, App Store/Play and children's-privacy rules, research methods, and a review checklist. Use it to review the UX of an existing screen or flow, to plan a flow quickly, to check a planned UI before building it, or as the rulebook for design-director and the UX architect, critic and accessibility agents. Use it whenever the user asks about UX, usability, user flows, empty/error/loading states, navigation, information architecture, onboarding, forms, or "is this a good experience", even if they don't say "UX".
---

The UX rulebook for every product in this workspace. It holds the rules; the modes below say how to use them. Read only the references the task needs.

## References

All in `~/.claude/skills/ux/references/`:

| File | Read when |
|---|---|
| `heuristics.md` | Any review or check: severity scale, Nielsen's heuristics as concrete checks, laws of UX, cognitive load |
| `ux-flows.md` | Planning or reviewing a flow: edge cases per screen, four kinds of empty, undo or confirm, containers, loading, learnability, session expiry |
| `ia-and-navigation.md` | IA, sitemaps, navigation model, search and filters, deep links |
| `patterns.md` | A screen with forms, lists or tables, onboarding, auth, notifications, permissions, paywall or checkout, settings, shared data, offline, toasts; deceptive patterns |
| `content.md` | Any UI copy, errors, empty states, notifications, permission and paywall text, localization |
| `platform.md` | iOS (Liquid Glass), Android (Material 3 Expressive) and web browser conventions: edge to edge, predictive back, links, history, URLs, responsive widths |
| `accessibility.md` | WCAG 2.2 AA and the iOS/Android rules, by stage (flows, design, built web, built mobile), Arabic and RTL |
| `ai-and-voice.md` | Any AI or voice feature: expectations, uncertainty, errors, latency, control, data disclosure, voice confirmation and error handling, AI for children |
| `store-and-legal.md` | Paywalls, subscriptions, sign-in, account deletion, permissions, push, anything for children, streaks and rewards: App Store, Google Play, COPPA, UK AADC, EU DSA, renewal laws |
| `kids-and-habits.md` | Anything children use, habits, streaks, badges, rewards, praise and cheers, parent and child roles |
| `arabic-mena.md` | Shipping in Arabic or to Egypt, Saudi Arabia or the UAE: digits, weeks and Hijri, names, phones, addresses, payments, OTP, tone, typography, bidi edge cases |
| `research.md` | Choosing a validation method, writing test tasks, synthesis, analytics for UX |
| `review-checklist.md` | Every review and pre-build check: the item-by-item list |
| `resources.md` | Primary sources to cite or to settle a disagreement |

Mobile and web: every rule applies to both unless it's labeled. Single-platform rules sit in their own sections (`ia-and-navigation.md` 3 mobile and 4 web, `accessibility.md` 4 built web and 5 built mobile, `platform.md` iOS, Android and Web) or start with "Mobile:" or "Web:". When reviewing or planning one surface, skip the other's sections; for a product with both, check each flow on both, since the same job often needs a different layout (a sheet on mobile, a side panel on web).

Visual rules (color, type, layout, motion, design system, brand) live in `~/.claude/skills/design-director/references/`.

## Modes

Pick the mode from the request. If it's ambiguous, take the closest one and say which one you used in the first line.

### Review an existing screen or flow

"Review the UX of the invite flow", "why do users drop off at checkout".

1. Find what's built: the route or screen files, the components, and the backend data the screen gets, so every state you judge is one the app can actually reach. If the app is running and the user says so, look at it (Playwright for web, Expo automation for an existing simulator); never start a build or a server just to look.
2. Read `heuristics.md`, `review-checklist.md`, and the references for the patterns on screen.
3. Walk the flow as the user, step by step, through each state in the checklist.
4. Report findings ranked by severity, then frequency:

```
## <Screen or flow> — UX review

**Verdict**: one line.

| # | Severity | Where (file:line or screen + state) | Problem | Rule | Fix |
|---|---|---|---|---|---|

**Not checked**: what you couldn't see and why (states you couldn't reach, no running app).
```

Each finding is concrete: what the user sees or can't do, the rule it breaks (`heuristics.md` #3, `patterns.md` 1, WCAG 3.3.1), and an exact fix (copy rewrite, component, state to add). Don't pad with praise or generic advice. For a full accessibility pass, recommend `accessibility-auditor`; for visual fidelity against a design, `ui-reviewer`.

### Plan a flow quickly

"Plan the invite flow", "what screens do we need for account deletion". For a lightweight plan inline, outside the design-director workflow.

1. Read the code and backend for what exists, as in a review; note gaps instead of inventing endpoints.
2. Read `ux-flows.md`, the matching `patterns.md` sections, and `accessibility.md` section 2.
3. Output:
   - The job the flow serves and its success event.
   - A step table: step, screen, user action, system response, and what happens on error, offline, empty, permission denied, and interruption. Mark undo points.
   - A Mermaid diagram when the flow branches.
   - The screen list with the states each needs.
   - Gaps (backend or app) and open decisions, each with your recommendation.

When the request is for a whole app or surface, a redesign, or anything to be recorded in Linear and Penpot, use the `design-director` skill, which runs `mobile-ux-architect` and `web-ux-architect` with these references.

### Check before building

"I'm about to build the settings screen", or a spec or Linear issue for a UI feature that hasn't been coded yet. Run `review-checklist.md` against the spec or issue, and return the missing states, rules and copy as a short list the implementation must cover, written as acceptance criteria. Keep it to what changes the build; don't redesign.

### Reference

Under `design-director`, or from an agent prompt: read the file the task points to and apply it. Agents get absolute paths to these files in their prompts.

## Keep it current

- `platform.md` dates from 2026-10, and `store-and-legal.md`, `ai-and-voice.md`, `arabic-mena.md` and `kids-and-habits.md` from 2026-11; each lists what it couldn't verify and what isn't covered yet. Store and legal rules change often: re-check the source before a design depends on one.
- `platform.md`: at each OS cycle (WWDC in June, Android releases), research changes with `web-researcher` and update it.
- When a review or plan settles a rule that isn't here and will recur, add it to the matching reference in the same style: a rule, why it matters if not obvious, and a source link where one exists.
