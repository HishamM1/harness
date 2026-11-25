# UX research

Read before deciding how to validate a flow or IA, when writing a test plan, or when the user asks what users think. For success metrics per design (HEART) and design QA of built screens, see `~/.claude/skills/design-director/references/validation.md`.

## 1. Pick the method by the question

| Question | Method | Size |
|---|---|---|
| What are people trying to do, and what's in their way? | Interviews about recent real behaviour ("tell me about the last time…") | 5–8 per segment |
| Can people use this flow? | Moderated or unmoderated usability test with tasks | 5 per round finds most problems; iterate rather than test once big. [NN/g](https://www.nngroup.com/articles/how-many-test-users/) |
| Can they find things in this structure? | Tree test, first-click test | `ia-and-navigation.md` section 2 |
| Which version performs better? | A/B test on a live metric | Needs traffic; decide the metric and duration before starting |
| What actually happens in the product? | Analytics funnels, paths, session replays (PostHog) | Find where people drop off, then watch replays of those sessions |
| How do people feel about it? | Short in-product survey at the moment (one question, then optional why) | Pair with behaviour; opinions alone mislead |

Prefer behaviour (what they did) over opinion (what they say they'd do). Never ask "would you use this?".

- Deciding what to build: map interview stories into an opportunity solution tree, one outcome at the root; pick one opportunity, compare at least three solutions for it, and test the riskiest assumption first ([Torres](https://www.producttalk.org/opportunity-solution-trees/)).
- Inclusion pass on a flow: check it against the 11 barriers in the GOV.UK service manual (awareness, device skills, time, enthusiasm, access, comprehension, evidence, self-confidence, finance, trust, emotional state). A stressed or first-time parent hits several at once ([GOV.UK inclusion](https://www.gov.uk/service-manual/design/making-your-service-more-inclusive)).

## 2. Writing tasks

- A goal in the user's life, not a tour of the UI: "You're out of milk; get it on the family list", not "Tap the plus button".
- Don't use the words on the screen in the task; it turns the test into word matching.
- Each task has a success criterion written before the session.
- Order from easy to hard; end with an open question about what was confusing.

## 3. Running and synthesis

- Watch without helping; when they ask, turn it back ("What would you expect?").
- Record per task: success, fail or assisted; time; where they hesitated, misread or backtracked; what they said.
- Synthesis: group observations by problem, not by participant; count how many hit each one; rate severity (`heuristics.md` section 1); a task most people fail is a blocker.
- Report each finding as: what happened, how many, why we think it happened, the fix to try. Quote the user's words.
- Include at least one Arabic speaker when the product ships in Arabic, and one person using a screen reader or large text when the flow is used by everyone.

## 4. Analytics for UX

- Every planned flow names the event that marks success and the step where drop-off is watched (`ux-flows.md`). If the event doesn't exist, the hand-off asks for it.
- Funnels: define the steps as events, compare the drop between steps, then watch replays of sessions that dropped at the worst step.
- Rage clicks, dead clicks and repeated back-and-forth in replays point to broken affordances.
- Search terms with no result are a free list of missing content and wrong labels.
