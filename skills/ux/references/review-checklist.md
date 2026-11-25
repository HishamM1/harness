# UX review checklist

Use for a UX review of something built or a check of something about to be built. Go through every section that applies to the screens in scope. Each item is a question; a "no" is a finding. Severity follows `heuristics.md` section 1.

## 1. Job and structure

- [ ] The screen serves one primary job, and the primary action for it is the most prominent thing on the screen.
- [ ] The most frequent job is reachable in the fewest taps or clicks; the count is known.
- [ ] Labels use the user's words, and the same concept has the same name everywhere.
- [ ] The user can tell where they are, how they got here, and how to go back (`ia-and-navigation.md` section 6).

## 2. States (`ux-flows.md`)

For every screen, check that each state exists and is designed, not just the populated one:

- [ ] Loading (skeleton, spinner or nothing, by duration)
- [ ] Empty: first use, no results, error, offline, each distinct
- [ ] One item, and many items (long lists, pagination)
- [ ] Long content: long names, long Arabic strings, large numbers
- [ ] Error, including partial failure in a list
- [ ] Offline and slow network
- [ ] Permission denied (OS permission or role)
- [ ] Paywall or plan limit
- [ ] Interrupted: app backgrounded, session expired, another device changed the data

## 3. Actions and feedback

- [ ] Every action gives feedback within ~100 ms and shows its result or failure.
- [ ] Reversible actions offer undo; irreversible ones and actions on others' data confirm, with the consequence and an action-named button.
- [ ] No input is lost on error, back, interruption or re-authentication.
- [ ] Destructive actions are separated from frequent ones and styled as destructive.

## 4. Forms (`patterns.md` section 1)

- [ ] Only necessary fields; visible labels; right keyboard and autofill.
- [ ] Validation timing is right; errors are specific, next to the field, and focus moves to the first one.
- [ ] The keyboard doesn't cover the field or the submit button.

## 5. Platform (`platform.md`)

- [ ] Mobile: native back behaviour (swipe back, predictive back) works; edge to edge with insets handled; targets 44 pt / 48 dp; primary actions in thumb reach.
- [ ] Web: URL holds state; back and forward work; navigation uses real links (new tab, copy link); each view has a tab title; keyboard reaches everything; hover is never the only path; layout works from 360 px to wide (`platform.md`, Web).

## 6. Accessibility (`accessibility.md`)

Quick pass only; the full audit is `accessibility-auditor`'s job.

- [ ] Every control has a name; icon-only buttons are labeled.
- [ ] Gestures have alternatives; nothing relies on color alone.
- [ ] Text scales to 200% without breaking; contrast passes in light and dark.
- [ ] Status changes are announced.

## 7. Arabic and RTL (`accessibility.md` section 6, `content.md` section 3)

- [ ] The layout mirrors; directional icons flip, and the ones that shouldn't (media, clocks, logos) don't.
- [ ] Mixed Arabic and English strings keep their order; digits are consistent.
- [ ] Plurals and gender are handled through the platform, not string concatenation.
- [ ] Number, phone and OTP fields accept Arabic-Indic and ASCII digits; week start and weekend come from the region (`arabic-mena.md`).
- [ ] Phone numbers, emails and URLs inside Arabic text render as LTR runs.

## 8. Content (`content.md`)

- [ ] Buttons are verbs; errors say what happened and what to do; tone fits the moment.
- [ ] Permission prompts, paywall copy and notifications follow their rules.

## 9. Trust (`patterns.md` section 11)

- [ ] No deceptive patterns; prices, trial end and cancellation are plain; consent starts off.

## 10. Store, legal and children (`store-and-legal.md`)

- [ ] Paywall states price, period, auto-renewal and trial terms; restore purchases exists; the dismiss control is visible.
- [ ] Account deletion works in the app (and from the web for Google Play).
- [ ] Anything a child uses: streaks, reminders and push start off and are parent-controlled; purchases and links sit behind a parental gate; no third-party analytics or ads.
- [ ] Kids' screens: targets sized for the age, simple gestures with an alternative, pictures or audio for pre-readers; streaks have grace and no guilt; praise names effort, not traits; no sibling rankings (`kids-and-habits.md`).

## 11. AI and voice (`ai-and-voice.md`)

- [ ] The AI says what it can't do, marks its output, and never dead-ends: there's an edit, retry and a manual path.
- [ ] Irreversible or other-person actions need the user's confirmation; data sent to a model is disclosed and consented to.
- [ ] Voice: implicit confirmation by default, an editable transcript, a visible stop, and a non-voice way to do the same thing.

## 12. Measurement (`research.md` section 4)

- [ ] The flow has a success event and a known drop-off step to watch.
