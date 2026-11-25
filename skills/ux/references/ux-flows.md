# UX flow rules

Read before planning flows, IA or a screen/page inventory, together with section 2 of `accessibility.md` (gesture and voice alternatives, code sign-in, announcements).

## Edge cases per screen

A flow isn't ready until every screen covers: empty, one item, maximum (many items), long content (long names, Arabic text), error (including partial failure in a list), loading, offline, permission denied.

## Four kinds of empty

- **First use**: explain what will appear here and offer the one action that fills it.
- **No results**: echo the query or filters and offer to clear them.
- **Error**: plain language, what happened, a retry; never technical text.
- **Offline**: environmental, not the user's fault; show cached data if there is any and say when it will sync. Distinct from error.

## Undo or confirm

- Reversible action on the user's own data: do it, then offer undo for 5–10 s.
- Irreversible action on their own data: confirm first.
- Action affecting other people's data (household members): always confirm.
- Bulk action: confirm with the count.
- Confirmation copy restates the action and its consequence ("Delete 3 lists? Their items are deleted too."), and the button names the action, not "OK".

## Containers

- The user needs to see what's behind it: sheet or drawer.
- The user needs full focus: full screen or modal.
- More than one step: a screen or page, never a modal.

## Loading

Skeleton when the layout is known and the wait is about 1–3 s; spinner when the duration is unknown; nothing for under ~500 ms. Never both at once.

## Learnability walkthrough

For any flow that's new to users, at each step ask: will they try to do this, will they see the control, will they connect its label to what they want, will they see that it worked? Any "no" is a finding to fix before visuals.

## Session expiry

Warn and offer to extend; never log out silently and lose input.

Navigation models, web and mobile, are in `ia-and-navigation.md`.
