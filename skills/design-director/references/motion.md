# Motion and micro-interactions

Read before specifying, building or reviewing anything that moves, responds to touch, or plays a sound or haptic. The bar is premium: every tap answers at once, everything moves as one physical system, nothing waits on an animation, and the details hold up when slowed down to a quarter of real speed.

## Contents

1. Principles
2. Tokens
3. Touch feedback
4. Haptics
5. Patterns
6. Gestures
7. Reduced motion
8. Performance
9. Asset pipeline
10. Spec format
11. Review

## 1. Principles

- Motion answers something: the user's action, a state change, or where an element came from and went. Motion that answers nothing is decoration; cut it.
- Feedback starts on touch-down, inside one frame. Waiting for touch-up or for the network feels cheap.
- Everything can be interrupted. A sheet dragged mid-open, a tab switched mid-transition, a toggle tapped twice: the animation retargets from where it is, carrying its velocity, and never snaps or queues.
- Springs for anything a finger moves or that moves in space; timed curves only for opacity and color.
- One signature moment per surface (the voice orb, finishing a list, the site hero). Spend the boldness there; everything else is quick and quiet.
- Motion never blocks: content is readable and tappable while it settles, and no flow waits for an animation to finish.
- One system: the same tokens on mobile, web and desktop, so a sheet, a toast or a check feels the same everywhere.

## 2. Tokens

Defined once in the `Design System` doc and the tokens package; components use the names, never raw numbers. If the app already has motion tokens, its values win: map each one to the role below in the `Design System` doc, flag gaps (a role with no token, a platform with no tokens) and drift (raw numbers in components), and change a value only through a logged decision. Starting values for a product with none, tuned on a real mid-range Android and an iPhone before they're settled:

| Token | Use | Value |
|---|---|---|
| `duration-instant` | press states, color, focus ring | 100 ms |
| `duration-quick` | toggles, checks, small fades, tooltips | 150–200 ms |
| `duration-standard` | sheets, dialogs, cards expanding, toasts | 250–300 ms |
| `duration-emphasized` | the signature moment, onboarding | 400–500 ms |
| `ease-enter` | elements arriving (decelerate) | `cubic-bezier(0.2, 0, 0, 1)` |
| `ease-exit` | elements leaving (accelerate) | `cubic-bezier(0.3, 0, 1, 1)` |
| `spring-snappy` | press, toggles, chips | damping 20, stiffness 400 |
| `spring-default` | sheets, cards, layout changes | damping 22, stiffness 220 |
| `spring-gentle` | large surfaces, page-level moves | damping 26, stiffness 140 |
| `spring-bouncy` | celebration only (task done, list completed) | damping 12, stiffness 220 |
| `stagger` | items entering in a group | 30–40 ms, at most 6 items, the rest together |

- Exits run at about 70% of the enter duration and use `ease-exit`; leaving should never feel slower than arriving.
- Nothing in regular UI runs over 500 ms; anything over 800 ms is a finding.
- Linear easing only for spinners, progress and continuous loops.
- Movement distance stays small: elements enter from 8–16 px away, not from off-screen, unless the element itself lives off-screen (a sheet, a drawer).

## 3. Touch feedback

- Every touchable responds on press-in: scale to 0.97 (cards and rows 0.98, small icon buttons 0.92) and/or a pressed surface token, released with `spring-snappy`. If the press is cancelled (finger slides off), it springs back without firing.
- Disabled controls don't animate on press; loading controls keep their size and swap the label for a spinner in place, so nothing jumps.
- Toggles, checkboxes and segmented controls move their thumb or indicator with a spring and tint with `duration-quick`; the state change shows before the request returns (optimistic), and rolls back with an explanation if it fails.
- Successful actions confirm where the action happened: a check that draws in, the item settling into place, a count that rolls. A toast is for results that happen elsewhere or later.
- Numbers that change (counts, totals, timers) roll or crossfade digit by digit instead of jumping.

## 4. Haptics

Through `expo-haptics`. Haptics are part of the feedback, not an extra:

| Moment | Haptic |
|---|---|
| Toggle, picker detent, snapping to a point, reorder crossing a slot | `selectionAsync` |
| Drag pickup, long-press menu opening, primary action pressed | `impactAsync(Light)` (Medium for heavy objects) |
| Task or flow completed (item checked off, list finished, saved) | `notificationAsync(Success)` |
| Action failed, validation blocked submit | `notificationAsync(Error)`; `Warning` for a recoverable limit |

- At most one haptic per user action, fired at the visual peak (when the check lands, not when the finger lifts).
- Never on scroll, on every tap, on screen load, or on things the user didn't do (except a high-value event they're waiting for).
- Android devices vary widely; test on a mid-range one, and prefer `selectionAsync` and light impacts there.

## 5. Patterns

- **Lists**: new items enter with a fade plus 8 px rise and the rest of the list shifts with a layout transition (`LinearTransition` with `spring-default`); removed items collapse their height while fading, so nothing jumps. No entrance animation on first load beyond one staggered pass, and none on scroll or re-render.
- **Checking off**: strike or fade the text, draw the check, move the item to its new place with a spring, `Success` haptic. Undo puts it back along the same path.
- **Sheets and dialogs**: native sheets with detents where the platform provides them; the backdrop fades with `duration-standard`; dragging follows the finger and dismisses on distance or velocity.
- **Navigation**: keep the platform's native stack transitions and back gestures; don't replace them with custom ones. Shared-element transitions only where the element visibly travels (a list item opening into its detail) and only once they run smoothly on the low-end test device.
- **Loading**: skeletons with a soft shimmer (one sweep per 1.2–1.5 s, low contrast); content crossfades in over `duration-quick` without shifting layout. Pull to refresh follows the finger and has a tap alternative.
- **Empty to filled**: the first item arriving in an empty state replaces the illustration with a crossfade, not a cut.
- **Errors**: a field that fails shakes once horizontally (3 cycles, 4–6 px, under 300 ms) with the `Error` haptic and the message; never shake anything on a timer.
- **Voice and live states**: listening, thinking and speaking are distinct, continuous animations driven by real input (audio level), so the user can tell them apart without reading.
- **Web**: hover is a preview, never the only way to see something; hover transitions `duration-instant`; one orchestrated reveal for the site hero, not fade-ups on every section; scroll never hijacked.

## 6. Gestures

- Follow the finger 1:1 while it's down; resist past the limits with rubber-banding instead of hard stops.
- On release, decide by distance or velocity (a fast short flick counts), then hand the release velocity to the spring so the motion continues the throw.
- Every gesture has a visible or accessible alternative (see `~/.claude/skills/ux/references/accessibility.md` section 2).
- Gestures run on the UI thread (Gesture Handler with Reanimated worklets); a gesture that waits on JavaScript stutters.

## 7. Reduced motion

- When the system's reduce-motion setting is on, movement becomes a crossfade or an instant change (`ReduceMotion.System` on Reanimated animations, `useReducedMotion` for custom ones, `prefers-reduced-motion` on web). Spinners, progress and the voice states keep running, reduced to opacity or scale under 5%.
- Haptics stay; they aren't motion.
- No parallax, continuous rotation, large zooms or auto-playing loops longer than 5 s without a pause control (WCAG 2.2.2), and nothing flashes more than 3 times a second.

## 8. Performance

- Animate `transform` and `opacity` only; never width, height, top, left, margin or padding on the hot path. For height changes use layout animations, which measure once.
- 60 fps on the low-end test device and 120 fps on ProMotion and high-refresh Android: every animation runs on the UI thread (Reanimated worklets, CSS transitions on web), never from JavaScript timers or React state per frame.
- Judge on a release build, not dev mode; dev builds drop frames that release doesn't.
- Asset budgets: Lottie under 100 KB (prefer `.lottie` over raw JSON), Rive under 200 KB per file, no embedded raster images in either unless they're the point; 3D renders ship as optimized stills or short video, never as real-time 3D in the app.

## 9. Asset pipeline

Pick the cheapest tool that reaches the bar:

| Need | Tool |
|---|---|
| Press states, toggles, lists, sheets, layout, gestures | Code: Reanimated 4 and Gesture Handler (web: CSS transitions or Motion) |
| Illustrations or characters that react to state or input (empty states that respond, mascot, onboarding, the voice orb's character) | Rive, with a state machine whose inputs the app sets |
| One-shot decorative animation (success burst, onboarding loop) | Lottie (`.lottie`), from Rive's or LottieFiles' tooling |
| Shaders, gradients that move, particles, audio-reactive visuals | Skia (`@shopify/react-native-skia`) |
| 3D brand renders, hero objects, app-store and marketing visuals | Blender, rendered to stills, PNG sequences or video |

- Runtimes: `@rive-app/react-native` (not the legacy `rive-react-native`), `lottie-react-native`, `@shopify/react-native-skia`; each needs a dev build, and adding one is a dependency decision logged in `Design Decisions`. Shared-element transitions in Reanimated 4 are still behind a flag and experimental; don't design a flow that depends on them.
- Rive state machines: name inputs by meaning (`isListening`, `level`, `complete`), one state machine per artboard, every state reachable from the app and a reduced-motion state. The spec lists the inputs and what triggers each.
- Rive assets are authored as text with the `rive` CLI through `motion-designer`: RML markup and state machines in a project outside the repo, checked with `--verify`, `inspect --summary` and headless `--screenshot` renders of each state. Prefer state machines without scripts; scripted files need signing (`--publish`, the user's login) and `rive aot` for app builds. `rive push` and `--publish` upload to the user's Rive account, so only when the user asks. The user watches the result live with `rive <dir>`.
- Illustrations from Recraft are the source art; animate them in Rive by separating parts into layers, or re-draw them there. Keep the style id's look.
- Every asset has a static fallback (the first or last frame) for reduced motion and for loading.
- Animated assets are brand assets: their source files and exports are recorded on the Penpot `Brand` page with where they're used.

## 10. Spec format

Penpot shows states, not motion. For every interaction in a settled design, the `Design System` doc (shared patterns) or the hand-off issue (screen-specific) carries a row:

| Trigger | What changes | From → to | Token | Haptic | If interrupted | Reduced motion |
|---|---|---|---|---|---|---|
| Tap check on a list item | check draws, text fades to 50%, item moves to Done | unchecked → checked | `spring-default`, check `duration-quick` | Success at check landing | second tap reverses from current point | instant state change, crossfade |

Use Penpot prototype interactions to show navigation between boards; link a reference video when the feel matters more than the table can say.

## 11. Review

- Motion is reviewed in motion, never from stills. Web: record the flow with Playwright's video or a screencast. Mobile: the user records the screen on a device or simulator with a release-like build; never start builds or emulators yourself.
- Watch at full speed for feel, then frame by frame or at 0.25× for jank, snaps, overlapping moves and things arriving out of order.
- Check against the spec rows: tokens used, interruption, haptic timing, reduced-motion version (toggle the system setting), low-end Android frame rate.
- Findings name the interaction, what was seen at which moment, the spec value it breaks, and the exact fix.
