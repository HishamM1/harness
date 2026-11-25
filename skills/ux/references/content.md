# Content design

Read before writing or reviewing any UI copy, notification, empty state, error, paywall, onboarding or store text. Copy is design: it ships in every screen, and it's checked like any other part of a round.

## 1. Voice and tone

- The voice lives in the brief as "this, not that" pairs (`~/.claude/skills/design-director/references/brief-and-decisions.md`). Every round's copy is checked against them.
- Tone shifts by moment: playful in onboarding, empty states and celebrations; plain and calm in errors, billing, deletion, privacy and anything about money or other people's data. A joke in an error message is a finding.
- Humor never at the user's expense: no shaming for an unfinished list or a missed chore.

## 2. Writing rules

- Say what happens, in the user's words: verbs on buttons ("Add item", not "Submit"; "Delete list", not "OK"). The button label in a confirm dialog repeats the action.
- Cut words: people scan rather than read, so lead with the conclusion, write half the words you drafted, and use descriptive headings and lists ([Nielsen, how users read](https://www.nngroup.com/articles/how-users-read-on-the-web/)). Design and test with real content, never lorem ipsum: real names, long Arabic strings, large counts ([UX Myths](https://uxmyths.com/post/718187422/myth-you-dont-need-the-content-to-design-a-website)).
- Never point by color, position or shape ("tap the green button", "the menu on the left"); it breaks for screen readers, RTL and redesigns. Link and button text makes sense on its own. No humour in errors. The product says "you"; when the user speaks (a checkbox, a button they press about themselves) use "I" or "my" ([GOV.UK UI writing](https://www.gov.uk/service-manual/design/writing-for-user-interfaces)).
- Front-load: the important word first in titles, rows and notifications. One idea per sentence; sentence case everywhere except proper names.
- Errors say what happened, why if it helps, and what to do next, near the field that caused it. Never blame ("You entered an invalid…").
- Empty states: a headline and one line of body, plus the action (`ux-flows.md`, Four kinds of empty).
- Numbers and dates in the user's locale format; relative time ("2 min ago") for recent activity, absolute dates past a week.
- Notifications name who and what ("Mona added milk to Groceries"), stay under about 60 characters for the title, and open the exact place they mention.
- Permission prompts (notifications, microphone, location, contacts) are asked in context, right before the feature needs them, after a short in-app explanation of the benefit; never on first launch in a row. A denial leaves a clear path to the setting later.
- Paywalls state what's free, what's paid, the price per period, the trial end date, and how to cancel, in plain words; the close control is visible and not delayed. Follow the stores' review rules for subscription copy.
- Rating prompts only after a success moment and never after an error; use the system prompt, which limits frequency.

## 3. Localization

- Strings are written to be translated: no sentences built from fragments, no text in images, placeholders named (`{member} added {item}`).
- Plurals through the platform's plural rules (ICU): Arabic has six forms (zero, one, two, few, many, other); English two. Never "item(s)".
- Gender: Arabic verbs and adjectives agree with gender; prefer phrasings that avoid it or use the profile's chosen form, and test both.
- Layout allows for expansion: German and Russian run 30–40% longer than English; Arabic is often shorter but taller (`~/.claude/skills/design-director/references/type-and-layout.md`). Design the longest real string, not the English one.
- Arabic strings are written and reviewed with the `arabic-ux-writing` skill (register, gender-neutral forms, six plural forms, glossary).
- Arabic copy is written by a fluent writer in the product's chosen register (Egyptian, Gulf or Modern Standard), consistent across the app; machine translation is a draft, never the final.
- Mixed-direction strings (Arabic with English names, numbers, URLs) are checked for bidi ordering on device.

## 4. Review

The critic checks copy on every round (`~/.claude/skills/design-director/references/critique.md`, Copy). Findings quote the string, name the rule, and give the rewrite.
