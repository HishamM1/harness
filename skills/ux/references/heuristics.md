# Heuristics and laws

Read before any UX review or pre-build check. Each heuristic lists what to look for in this kind of product (mobile app, web dashboard, marketing site), so a review finds concrete problems instead of restating the principle.

## Contents

1. Severity
2. Nielsen's 10 heuristics, as checks
3. Laws that decide layout and flow
4. Cognitive load

## 1. Severity

Same scale as `accessibility.md`, so findings from both merge into one list:

- **Blocker**: the user can't finish the task, loses data, pays or shares something they didn't mean to, or is misled.
- **Major**: they finish, but with real effort, a wrong turn, a support ticket, or a likely drop-off.
- **Minor**: friction or inconsistency that doesn't stop anyone.

Weigh frequency (how many users hit it), impact (how bad when they do) and persistence (once, or every time). A minor issue on the most frequent job can outrank a major one on a settings page nobody opens; say so when you re-rank.

## 2. Nielsen's 10 heuristics, as checks

1. **Visibility of system status**: every tap or click gets feedback within ~100 ms (pressed state, haptic); anything over ~1 s shows progress, and over ~10 s a percent-done or step indicator plus cancel ([Nielsen, response times](https://www.nngroup.com/articles/response-times-3-important-limits/)); repeat taps on a control that's already working are ignored, so nothing submits twice ([Tognazzini](https://asktog.com/atc/principles-of-interaction-design/)); saves, syncs and uploads show that they finished and when they fail; background changes by other people are visible. Look for: buttons with no pressed or loading state, silent failures, optimistic updates that roll back without saying so.
2. **Match with the real world**: labels in the user's words, not the database's (`household`, not `tenant`; `Remove`, not `Detach`); order follows the user's mental model (by date for history, by store aisle for shopping). Look for: internal names, enum values and IDs on screen.
3. **User control and freedom**: undo over confirm for reversible actions (`ux-flows.md`); every flow can be left without losing input; back goes where the user expects; drafts survive interruption. Look for: modals with no close, multi-step forms that reset on back, no way out of onboarding.
4. **Consistency and standards**: the same word, icon and position for the same thing everywhere; platform conventions win over invention (`platform.md`). Look for: two names for one concept, a destructive action in the primary-button style, a custom back button that breaks swipe back or predictive back.
5. **Error prevention**: constrain input instead of rejecting it (pickers, masks, disabled-until-valid only when the reason is shown); defaults that are safe; confirm only what can't be undone. Look for: free text where a choice list fits, dates typed by hand, destructive actions next to frequent ones.
6. **Recognition over recall**: show options instead of making people remember them; recent and suggested items; the context of the previous step visible. Look for: codes or names users must remember between screens, empty search fields with no suggestions.
7. **Flexibility and efficiency**: shortcuts for frequent users that don't get in the way of new ones (keyboard shortcuts on web, long press and widgets on mobile, bulk actions, saved filters). Look for: a frequent job that takes the same number of steps on the hundredth use as the first.
8. **Aesthetic and minimalist design**: every element on a screen earns its place for the job the screen serves; secondary information behind progressive disclosure, at most two levels deep, chosen by how often people use it; if a third level seems needed, cut features first ([NN/g](https://www.nngroup.com/articles/progressive-disclosure/)). Look for: two primary actions competing, banners stacked on banners, explanatory text nobody needs after the first use.
9. **Help users recognize, diagnose and recover from errors**: plain language, what happened, what to do, next to the cause (`content.md`); recovery keeps what the user entered. Look for: error codes, toasts that vanish before they can be read, forms that clear on error.
10. **Help and documentation**: help in context at the point of need (inline hints, empty states that teach), in the same place on every screen (WCAG 3.2.6). Look for: help only in a separate FAQ, tooltips hiding information required to finish the task.

## 3. Laws that decide layout and flow

- **Fitts's law**: time to hit a target grows with distance and shrinks with size. Primary actions big and in the thumb zone on phones (bottom third); destructive actions small and away from frequent ones. On touch, people switch grips constantly (about half one-handed, a third of those with the left thumb), the center of the screen is easiest to hit and the corners hardest, and taps miss: aim for about 7 mm targets in the center and about 12 mm at the edges and corners, and space risky controls apart ([Hoober 2013](https://www.uxmatters.com/mt/archives/2013/02/how-do-users-really-hold-mobile-devices.php), [Hoober 2017](https://www.uxmatters.com/mt/archives/2017/03/design-for-fingers-touch-and-people-part-1.php)). Hoober disputes the classic thumb-zone chart, so test reach on real devices rather than trusting a heat map.
- **Hick's law**: decision time grows with the number of choices. Cut choices on frequent paths; group and default the rest. It does not apply to a list the user scans for a known item (a contact list), only to choices they must weigh.
- **Jakob's law**: users spend most of their time in other apps and expect yours to work the same. Novel patterns need a reason worth the learning cost, logged as a decision.
- **Tesler's law**: complexity can't be removed, only moved. Decide who carries it; usually the system (smart defaults, inference), not the user.
- **Doherty threshold**: responses under ~400 ms keep people in flow. Use optimistic UI for actions that almost always succeed, and skeletons for loads.
- **Goal gradient and progress**: people speed up near a goal. Show progress in multi-step flows and onboarding; a checklist that starts partly done converts better than an empty one.
- **Peak-end rule**: people judge an experience by its most intense moment and its end. Design the success moment and the last screen of a flow; don't end on a paywall or an error.
- **Serial position**: first and last items in a list or nav are remembered best. Put the most important tab first or last, never buried in the middle.
- **Von Restorff (isolation)**: the one thing that looks different gets noticed. Only the primary action gets the accent; if everything is emphasized, nothing is.
- **Miller's 7±2**: about short-term memory, not a cap on menu items. Use it to argue against making people remember, not to limit a nav to seven entries.

Source: [Laws of UX](https://lawsofux.com/), [NN/g heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/).

## 4. Cognitive load

- One primary job per screen; a second job gets its own screen or a sheet.
- Chunk long forms and settings into labeled groups; one question per screen or page for complex or high-stakes forms ([GOV.UK question pages](https://design-system.service.gov.uk/patterns/question-pages/)).
- Defaults carry most users: pick the option most people want and make it pre-selected, except consent, payment and anything that shares data (those start off).
- Don't make people translate: units, currencies, dates and times in their locale and their time zone.
- Interruptions (permission prompts, rating prompts, upsells, tours) cost attention every time; each one needs a reason tied to the moment it appears.
