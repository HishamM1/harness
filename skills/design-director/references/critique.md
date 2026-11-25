# Critique rules

Read before reviewing a design round, an asset set, or a flow.

## Severity

- **Blocker**: the user can't finish the task, or an accessibility failure locks people out.
- **Major**: the user finishes, but with real delay, confusion or error.
- **Minor**: noticeable, but the user recovers without help.

Report the count per severity each round, so the caller can see the trend across rounds.

## Copy

- Buttons name the action ("Save list", not "Submit"). An action keeps its name through the flow: "Publish" ends in "Published", not "Success".
- Name things the way users think of them, not the way the system is built: "notifications", not "webhook config". Plain verbs, sentence case, no filler.
- Errors say what went wrong and how to fix it, next to the field that failed. They don't apologize and are never vague.
- Empty states explain and prompt the next action. Loading text says what is happening.
- Labels sit above inputs. Helper text and the error share one slot; the error replaces the helper.

## Controls and hierarchy

- Squint test: the primary action is the first thing you see. More than one primary button per section is a finding.
- Icon-only buttons need an accessible label (and a tooltip on web). Functional icons need a visible label unless they're universal (close, search, back).

## Dark mode

Shadows that disappear, borders with no dark token, brand color losing contrast, pure black surfaces with pure white text glaring. Check contrast in both modes.

## Motion

Judge against `motion.md`: its tokens, touch feedback, haptics, patterns and reduced-motion rules. On boards, check every interactive component has its motion spec row; on built screens, judge only from a recording, never from stills. Flag feedback that waits for touch-up or the network, animations that can't be interrupted, anything over 500 ms in regular UI, linear easing on UI, and haptics on things the user didn't do.

## Clutter

Each new element should say what it replaces. A net addition needs a stronger reason than "nice to have". Boldness goes in one place per screen: one memorable element, everything around it quiet. Name one thing to remove.

## Generic defaults

Flag any of these that the brief didn't ask for. They show up whatever the subject, so they read as templated:

- Identical rounded cards for everything, one radius regardless of hierarchy, the same soft grey shadow under each, gradient washes as decoration.
- Cream background with a serif display and a terracotta accent; near-black with one acid-green or vermilion accent.
- An all-caps tracked eyebrow above every heading; one word in a headline picked out in italic or color; "A · B · C" meta strings; "→" appended to buttons; a monospace face for small labels.
- Numbered markers (01 / 02 / 03) on content that isn't a sequence.
- The hero as a big number, small label, stats row and gradient accent.
- Fade-and-slide-up on every section, hover lift on every card.

Swap test for a direction: if the same palette, type and layout would come out for any product in this category, it isn't a choice yet.

## Accessibility

Check contrast and target sizes on every round. The full accessibility pass is `accessibility-auditor`'s job, against `~/.claude/skills/ux/references/accessibility.md`; if you see an accessibility problem, report it anyway.

## Brief compliance

At hand-off, add a table: each requirement from the brief and the flow, marked PASS, PARTIAL or FAIL, with what is versus what should be. No editorializing.
