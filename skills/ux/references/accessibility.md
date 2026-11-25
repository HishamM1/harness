# Accessibility rules

Read before planning flows, building components, or auditing anything. Target: WCAG 2.2 AA on web, plus the iOS and Android platform minimums on mobile. Accessibility is checked at every stage, because a missing focus state or label costs minutes in Penpot and days once it ships.

## Contents

1. Severity
2. Flows (before visuals)
3. Design (Penpot boards)
4. Built web screens
5. Built mobile screens (React Native / Expo)
6. Arabic and RTL
7. WCAG 2.2 AA checklist

## 1. Severity

- **Blocker**: someone using a screen reader, keyboard, switch, zoom or large text can't finish the task (unlabeled control, keyboard trap, gesture with no alternative, text under 3:1).
- **Major**: they finish, but with real effort or risk (wrong focus order, error announced nowhere, body text between 3:1 and 4.5:1, target under 44 pt / 48 dp).
- **Minor**: friction that doesn't stop anyone (verbose label, redundant hint).

Every finding names its criterion (WCAG number or platform rule), where it is, how it was measured, and the exact fix.

## 2. Flows

- Every gesture has a single-tap alternative: swipe to delete, drag to reorder, long press, pull to refresh (WCAG 2.5.1, 2.5.7).
- Voice is an input, never the only one: everything said can be typed or tapped, and spoken output also appears as text.
- Sign-in with an emailed code: the code field accepts paste and the platform's one-time-code autofill; never force typing from memory or splitting it across boxes that block paste (3.3.8).
- No step asks again for what the user already entered in this flow (3.3.7).
- Nothing important depends on a timeout; if a session or offer expires, warn and allow extending (2.2.1).
- Status changes the user doesn't trigger directly (sync done, item added by another member, upload finished) are announced (4.1.3).
- Help and contact live in the same place on every screen (3.2.6).
- Actions with money or data loss (subscriptions, deleting a household) can be reviewed and confirmed or undone (3.3.4).

## 3. Design

- Contrast computed from hex, in light and dark: body text 4.5:1, large text (24 px, or 18.5 px bold) 3:1, icons, borders of inputs, focus rings and state indicators 3:1 against what's next to them (1.4.3, 1.4.11). Placeholder text counts as text if it carries meaning; better, don't rely on it.
- Color is never the only signal: errors have text and an icon, selected states have a shape change or check, links in text are underlined (1.4.1).
- Every interactive component has a visible focus state with 3:1 contrast, distinct from hover and pressed (2.4.7). Sticky headers, sheets and the keyboard never cover the focused element (2.4.11).
- Targets: 44×44 pt iOS, 48×48 dp Android, 24×24 CSS px minimum on web with 44 preferred for primary actions. A small icon can keep its look with a larger hit area; annotate it.
- Labels are visible and above inputs; the placeholder is not the label (3.3.2). Errors say what's wrong and how to fix it, next to the field (3.3.1, 3.3.3).
- A large-text board for every key screen at 200% text size: nothing clips, truncates without a way to read it, or overlaps (1.4.4). Lines wrap; layouts stack.
- Annotate on the board: reading order where it isn't top-to-bottom, the accessible name of every icon-only button, headings, and what's decorative.
- Motion: nothing flashes more than 3 times a second (2.3.1); every non-essential animation has a reduced-motion version (a fade or none).

## 4. Built web screens

- Keyboard only: every action reachable with Tab, Shift+Tab, Enter, Space, Escape and arrows inside composite widgets; order follows the layout; no traps; dialogs move focus in, keep it there, and return it on close (2.1.1, 2.1.2, 2.4.3).
- Semantics: real `button` and `a` elements, one `main`, `nav` and headings in order, `lang` on `html` and on any passage in another language (1.3.1, 3.1.1, 3.1.2). Custom widgets have the right role, name, state and value (4.1.2). The visible label is part of the accessible name (2.5.3).
- Page titles name the page (2.4.2); a skip link or landmarks let screen-reader users jump past navigation (2.4.1).
- Reflow at 320 CSS px wide (400% zoom) without horizontal scrolling except for tables and maps (1.4.10). Text-spacing overrides don't clip (1.4.12).
- Tooltips and popovers can be dismissed with Escape, hovered without vanishing, and stay until dismissed (1.4.13).
- Form fields for personal data have `autocomplete` (1.3.5). Status messages use `role="status"` or `aria-live` (4.1.3).
- Single-key shortcuts can be turned off or remapped, or only work when a control has focus (2.1.4).
- Run axe (through Playwright `browser_evaluate` with axe-core from a CDN, if the page allows it) and treat its output as a starting point, not the audit: it finds about a third of real problems.

## 5. Built mobile screens

Read the components as well as the screenshots; most mobile accessibility lives in props. Checked against React Native 0.86 and Reanimated 4.5 type definitions (2026-11): the `accessibility*` props and their `role` / `aria-*` equivalents (`aria-label`, `aria-checked`, `aria-selected`, `aria-expanded`, `aria-busy`, `aria-disabled`, `aria-hidden`, `aria-modal`, `aria-live`) both work; follow whichever style the codebase already uses, don't mix them in one component.

- Every touchable has `accessibilityRole` (or `role`) and an `accessibilityLabel` when it has no visible text; icon buttons always do. Labels say what it does ("Delete list"), not what it looks like ("Trash icon"). Hints only when the result isn't obvious.
- State is exposed: `accessibilityState` for selected, checked, disabled, expanded, busy. Toggles and checkboxes announce their state.
- Grouping: a list row reads as one element (`accessible` on the row) with its actions available through `accessibilityActions`, not as five separate fragments.
- Gestures (swipe rows, drag handles, long press) have `accessibilityActions` with matching handlers, or a visible button.
- Modals and sheets trap the screen reader: `accessibilityViewIsModal` on iOS, `importantForAccessibility="no-hide-descendants"` on what's behind on Android; focus moves into the sheet and back on close.
- Status updates are announced with `AccessibilityInfo.announceForAccessibility` or `accessibilityLiveRegion` (Android).
- Text scales: no `allowFontScaling={false}`; `maxFontSizeMultiplier` only where a layout truly can't grow, and never on body text. Containers use min heights, not fixed heights.
- Small icons use `hitSlop` or padding to reach 44 pt / 48 dp.
- Announcements that must not cut off speech use `AccessibilityInfo.announceForAccessibilityWithOptions(text, { queue: true })` (iOS); time-limited UI (toasts with undo, auto-dismissing banners) reads `AccessibilityInfo.getRecommendedTimeoutMillis` (Android's "Time to take action" setting) instead of a fixed duration.
- Mixed-language content sets `accessibilityLanguage` (iOS) on English terms inside Arabic UI and vice versa, so VoiceOver uses the right voice.
- Tab bar items and other controls that can't grow with text size set `accessibilityShowsLargeContentViewer` with `accessibilityLargeContentTitle` (iOS), so a long press shows the enlarged label.
- Android: `screenReaderFocusable` makes a non-interactive container focusable as one unit when grouping with `accessible` isn't enough.
- Respect `AccessibilityInfo.prefersCrossFadeTransitions` (iOS) by swapping slides for cross-fades, and `isHighTextContrastEnabled` / `isDarkerSystemColorsEnabled` where custom colors would otherwise fight the setting.
- Reduced motion: animations check `AccessibilityInfo.isReduceMotionEnabled` or Reanimated's `useReducedMotion`; wrap the app in Reanimated's `ReducedMotionConfig` (`ReduceMotion.System`) so every animation follows the setting by default.
- Code inputs: `textContentType="oneTimeCode"` and `autoComplete="one-time-code"`; email fields `textContentType="emailAddress"`, `autoComplete="email"`, `keyboardType="email-address"`.
- Images: decorative ones are hidden from the screen reader; meaningful ones have a label.
- If a simulator or device with the dev build is already running and the caller says so, check with the Expo automation tools: find views by label, take screenshots at large text. Never start a build or a simulator yourself.

## 6. Arabic and RTL

- Layout mirrors: start/end, not left/right; directional icons (back, forward, progress, send) flip; logos, media controls, clocks and charts with a time axis don't.
- The screen reader reads in the right language: content in Arabic is marked Arabic (web `lang="ar"`, `dir="rtl"`; mobile follows the app locale). Mixed Arabic and English strings keep their order (use the bidi isolation the platform provides around English terms and numbers).
- Arabic needs more line height than Latin (about 1.5–1.6 for body) and its text often runs longer or shorter; designs leave room for both.
- Numbers and dates follow the locale setting; don't mix digit systems on one screen.

## 7. WCAG 2.2 AA checklist

Mark each PASS, FAIL, N/A or UNCHECKED (with why) in a full audit.

- **Perceivable**: 1.1.1 non-text content; 1.2.1–1.2.5 media alternatives (voice output needs text); 1.3.1 info and relationships; 1.3.2 meaningful sequence; 1.3.3 sensory characteristics; 1.3.4 orientation; 1.3.5 input purpose; 1.4.1 use of color; 1.4.2 audio control; 1.4.3 contrast; 1.4.4 resize text; 1.4.5 images of text; 1.4.10 reflow; 1.4.11 non-text contrast; 1.4.12 text spacing; 1.4.13 content on hover or focus.
- **Operable**: 2.1.1 keyboard; 2.1.2 no keyboard trap; 2.1.4 character key shortcuts; 2.2.1 timing adjustable; 2.2.2 pause, stop, hide; 2.3.1 three flashes; 2.4.1 bypass blocks; 2.4.2 page titled; 2.4.3 focus order; 2.4.4 link purpose; 2.4.5 multiple ways; 2.4.6 headings and labels; 2.4.7 focus visible; 2.4.11 focus not obscured; 2.5.1 pointer gestures; 2.5.2 pointer cancellation; 2.5.3 label in name; 2.5.4 motion actuation; 2.5.7 dragging movements; 2.5.8 target size (minimum).
- **Understandable**: 3.1.1 language of page; 3.1.2 language of parts; 3.2.1 on focus; 3.2.2 on input; 3.2.3 consistent navigation; 3.2.4 consistent identification; 3.2.6 consistent help; 3.3.1 error identification; 3.3.2 labels or instructions; 3.3.3 error suggestion; 3.3.4 error prevention; 3.3.7 redundant entry; 3.3.8 accessible authentication (minimum).
- **Robust**: 4.1.2 name, role, value; 4.1.3 status messages. (4.1.1 parsing is obsolete in 2.2.)
