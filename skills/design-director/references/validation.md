# Validation: design QA, testing and metrics

Read before settling a design that changes a core flow, before signing off a built screen, and when writing a decision's "how we'd know it's wrong".

## 1. Success metrics per design

- Each settled design names one or two metrics from HEART (Happiness, Engagement, Adoption, Retention, Task success), with the goal, the signal and the metric: "Goal: adding items by voice feels faster. Signal: users finish voice adds. Metric: voice add completion rate, and median time from tap to item saved."
- The metric goes in the decision entry's "wrong if" line and in the hand-off issue, with the analytics event it needs. If the event doesn't exist, the hand-off issue asks for it.
- After it ships, read the metric (PostHog or the product's analytics) at the time the decision named, and log the result in the decision entry: kept, tuned, or reversed.

## 2. Testing with people

- Before settling a flow that's new or core (onboarding, adding items, voice, paywall), test it with 5 people from the audience, including at least one in Arabic and one who uses a screen reader or large text when the flow is used by everyone. A clickable Penpot prototype or the built feature both work.
- Give a task, not a tour ("You're out of milk; get it on the family list"), and watch without helping. Note where they hesitate, misread, or fail.
- Findings go into the next round like critic findings, with severity; a task most people fail is a blocker.
- When testing with people isn't possible, say so in the decision entry and lean harder on the metric.

## 3. Design QA of built screens

- Before a design-related issue is marked done: the built screen is compared with its Penpot board in light, dark, Arabic RTL and the largest text size, on a small phone and a large one (`ui-reviewer` for visuals, `accessibility-auditor` for the full pass, a recording against the motion spec rows).
- Every state from the hand-off (loading, empty, error, offline, permission, paywall) is checked, not just the populated one.
- Findings name the screen, state, what's seen vs the board, and the token or spec it breaks. Fix-or-file: confirmed findings are fixed now, not parked.

## 4. Data visualization

Charts and stat displays (household analytics, chore fairness, admin dashboards) follow the `dataviz` skill: load it before designing any chart. Series colors come from the categorical set in `color.md`, every series is labeled directly or in a legend with a non-color cue, and charts have a text summary for screen readers.

## 5. Sound

If the product plays sounds (voice replies, confirmations), they are a designed set like haptics: short, consistent, quiet by default, respect the silent switch and system volume, and never the only signal. Voice output always has a text equivalent on screen (`~/.claude/skills/ux/references/accessibility.md`, 1.2).
