# Interaction patterns

Read the section for the pattern in front of you, when planning, reviewing or checking a screen before it's built. Each section is a set of rules that hold for both mobile and web unless it says otherwise. Flow-wide rules (empty states, undo or confirm, containers, loading) are in `ux-flows.md`.

## Contents

1. Forms and input
2. Lists, tables and bulk actions
3. Onboarding and first run
4. Authentication and account
5. Notifications and permissions
6. Paywalls, pricing and checkout
7. Settings
8. Collaboration and shared data
9. Offline and sync
10. Feedback, toasts and progress
11. Deceptive patterns to avoid

## 1. Forms and input

- Ask only what's needed now; every field earns its place, optional ones are marked "(optional)" rather than marking required ones. A question earns its place only if you can say why you need it, what you'll do with the answer, who must answer it, how you'll check it, and how you'll keep it current and secure ([GOV.UK form structure](https://www.gov.uk/service-manual/design/form-structure)).
- Long or branching flows: one question or decision per screen, the questions that rule people out first, the most common path designed first, and branches so people see only what applies to them. On mobile this also keeps the keyboard from hiding the form ([GOV.UK](https://www.gov.uk/service-manual/design/form-structure), [Smashing 2024](https://www.smashingmagazine.com/2024/04/things-users-would-appreciate-mobile-apps/)).
- Prefer closed questions, with an "I'm not sure" option where that's a real answer; keep help text to three lines and never use it to explain the interface ([GOV.UK questions](https://www.gov.uk/service-manual/design/designing-good-questions)).
- On mobile, use the device instead of typing where it fits: camera scan, location, biometrics, contacts and the platform pickers ([NN/g mobile UX](https://www.nngroup.com/articles/mobile-ux/)).
- One column; labels above fields; related fields grouped (address, card).
- Right control for the data: a switch for an instant on/off, a checkbox for a choice that's submitted later, radios for 2–5 exclusive options, a select or picker beyond that, a segmented control for 2–4 view modes.
- Right keyboard and autofill: `inputMode`/`keyboardType`, `autocomplete`/`textContentType` for name, email, phone, address, one-time code, new and current password (`accessibility.md` section 5).
- Validate on blur or submit, never on every keystroke while the user is still typing, and never before they've started; the exception is fields that are hard to get right (new password rules, username availability), which check live as the user types. Success is shown in words or with a check beside the field, not by color alone ([Wroblewski, inline validation](https://alistapart.com/article/inline-validation-in-web-forms/)); clear an error as soon as the field becomes valid. Empty required fields are flagged only on submit; fields that depend on each other (a date in three parts) are validated together; when a validator might be wrong (an unusual name or address), let the user confirm and continue ([Smashing 2022](https://www.smashingmagazine.com/2022/09/inline-validation-web-forms-ux/)). On submit with errors, move focus to the first one and show an error summary on long web forms.
- Never clear what the user typed because of an error. Keep drafts of long input across interruptions.
- Formats accepted loosely, shown strictly: phone numbers with or without spaces and country code, dates through a picker or three labeled fields, never a mask that blocks paste.
- Names: one "Full name" field unless the backend truly needs parts; no assumptions about first/last order or Latin characters.
- The submit button stays enabled and explains what's missing when pressed; a disabled button with no reason is a dead end.
- Multi-step forms show steps and progress, allow going back without losing input, and save between steps when the form is long.
- The keyboard never covers the focused field or the submit action (scroll into view; keyboard-avoiding layouts on mobile).

## 2. Lists, tables and bulk actions

- Mobile lists: one primary tap target per row (opens the item); secondary actions in swipe actions with a menu or button alternative.
- Web tables for comparing many records by several attributes; cards for browsing few rich items. Tables keep the header sticky, allow sorting by visible columns, and stack or scroll horizontally on narrow screens with the key column fixed.
- Pagination for content users navigate by position (admin tables); infinite scroll for feeds; "Load more" when the footer must stay reachable.
- Bulk actions: selection mode is explicit, the count of selected items is always visible, "select all" says whether it means this page or all matching results, and destructive bulk actions confirm with the count.
- Reorder by drag with a handle, plus "Move up/down" actions for keyboard and screen readers.
- Inline editing for single quick fields; a dialog or page for anything with validation across fields.

## 3. Onboarding and first run

- Time to first value is the metric: get the user to the moment the product helps them as fast as possible, and defer everything else (profile completion, preferences, invites, notifications).
- Let people try before an account where the product allows; ask for an account at the moment it's needed to save or share.
- No feature tours of the UI up front; teach in context with empty states and one-time hints at the point of use (TipKit on iOS), and by letting people do the task rather than read about it. Any tutorial is skippable, shown once, and findable again in help or settings. Don't teach how the OS works ([Apple onboarding](https://developer.apple.com/design/human-interface-guidelines/onboarding)).
- Collect preferences only when they change the first experience, with a default for each and a skip.
- Seed content or a template beats an empty first screen.
- Show progress in a setup checklist and let it be dismissed.
- Permission and notification prompts are not part of onboarding unless the core feature needs them right away (section 5).

## 4. Authentication and account

- Passwordless (email code or magic link) or social sign-in where the audience has it; passkeys where the platform supports them. If passwords exist: show-password toggle, paste allowed, no composition rules beyond length.
- One-time codes: one field, paste and OS autofill, resend with a visible countdown, the email address shown with a way to fix it (`accessibility.md` section 2).
- Sign-in and sign-up on one entry when possible ("Continue with email") so users don't have to remember which they did.
- Errors don't reveal whether an account exists where that leaks private information; they still tell the user what to try next.
- Sessions: long-lived on mobile; on web, warn before expiry and preserve input across re-authentication.
- Account deletion is findable in settings (App Store requires in-app deletion), explains what's deleted and what happens to shared data and active subscriptions, and confirms once. Data export before deletion where data is the user's.
- Signing out of a shared device clears personal data from the screen and the cache.

## 5. Notifications and permissions

- Ask for a permission at the moment its feature is used, after a short in-app explanation of the benefit (for notifications, also how often they'll come; [Smashing 2022](https://www.smashingmagazine.com/2022/04/guide-push-notifications-developers/)) (a pre-prompt with "Not now"); never on first launch in a row (`content.md`).
- Denied: the feature degrades gracefully and shows how to enable it later with a link to the system setting; never ask again in a loop.
- Every notification is actionable or genuinely informative, opens exactly what it mentions, and can be turned off by type inside the app.
- Group and throttle activity notifications (one summary for five items added); respect quiet hours and time zone.
- In-app: a badge or activity feed for things that can wait; banners only for what needs attention now.
- Email follows the same rules: who did what, one action, an unsubscribe per category.

## 6. Paywalls, pricing and checkout

- Show the paywall when the user reaches for a paid feature or after they've had value, not before they've seen the product. A hard paywall at launch needs a logged reason.
- State plainly: what's free, what's paid, price per period in local currency, trial length and the date it converts, how to cancel (`content.md`). Close control visible from the first frame.
- Recommend one plan; show the annual saving as a fact, not a countdown.
- Restore purchases is always reachable (store requirement).
- Web checkout: guest checkout where possible, total cost including tax and fees before the last step, no surprise add-ons, address and card autofill, clear errors per field. [Baymard checkout research](https://baymard.com/blog)
- After purchase: confirmation on screen and by email, the unlocked feature right there, and where to manage the subscription.
- Cancelling is as easy as subscribing: same channel, no maze, an offer at most once, and clear confirmation of when access ends.

## 7. Settings

- Every setting is a decision pushed onto the user: add one only when people genuinely differ, and make the default right for most so nobody has to visit settings ([Spolsky, Choices](https://www.joelonsoftware.com/2000/04/12/choices/)).
- Group by what users are trying to do (Notifications, Privacy, Account, Household), not by implementation.
- Changes apply immediately with visible feedback; no global Save button on mobile.
- Each setting's label says what it does when on; a one-line description if not obvious.
- Dangerous settings (delete, leave household, transfer ownership) are at the bottom of their group, styled as destructive, and confirm.
- Search in settings once there are more than about 25.

## 8. Collaboration and shared data

- Show who did what and when on shared items ("Mona added this 2 min ago").
- Changes by others appear live or on refresh with a subtle indicator, never by silently replacing what the user is editing; on conflict, keep both or ask.
- Roles are visible where they limit an action: a control the user can't use is hidden if it's never theirs, or disabled with the reason ("Only the owner can remove members") if they might expect it.
- Invites: share link and direct invite, a preview of what the invitee joins, expiry and revoke, a clear state for pending invites.
- Removing someone or leaving a group explains what happens to their data and the group's.

## 9. Offline and sync

- Decide per action whether it works offline: reads from cache, writes queued, or blocked with a reason.
- Queued writes look done but marked as pending, sync on reconnect, and surface failures with a retry; never drop them silently.
- An offline indicator is calm and environmental (`ux-flows.md`, Four kinds of empty), shown once, not on every screen as an error.
- Show data age when it matters ("Updated 3 h ago").
- After reconnect, conflicts follow section 8.

## 10. Feedback, toasts and progress

- Feedback lives where the action happened: inline confirmation, the item appearing in the list, a check on the button. Toasts are for results away from the action or with an undo.
- Toasts: one at a time, short, with at most one action (Undo, View), long enough to read and act on (about 5–10 s with an action), paused on hover (web) or focus, announced to screen readers (`accessibility.md`, 4.1.3).
- Progress: determinate when you know the total (upload, multi-step); indeterminate only when you don't; for long jobs, let users leave and notify them when it's done.
- Success moments for the first completion of a core job, not every action (`design-director/references/motion.md` for how they move).

## 11. Deceptive patterns to avoid

These are blockers in a review regardless of what they do to conversion; regulators in the EU and US act against them, and app stores reject several. [deceptive.design](https://www.deceptive.design/)

- Confirmshaming ("No thanks, I don't like saving money").
- Pre-selected consent, upsells or add-ons; bundled consent.
- Hidden costs revealed at the last step; drip pricing.
- Fake urgency or scarcity (timers that reset, invented stock).
- Roach motel: easy to subscribe, hard to cancel or delete the account.
- Forced continuity: a trial that converts without a clear reminder of date and price.
- Disguised ads, trick questions (double negatives), nagging that can't be permanently dismissed.
- Visual interference: the option the business wants styled as the only one, the user's choice hidden or greyed.
- Privacy zuckering: defaults that share more than the user would choose.
