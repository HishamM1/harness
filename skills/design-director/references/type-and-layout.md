# Type, layout and icon system

Read before defining the type scale, spacing or grid, choosing an icon library, or laying out any screen.

## 1. Type scale

- One scale shared by every platform, defined as tokens (`type-display`, `type-title`, `type-body`, `type-label`, `type-caption`), each with size, line height, weight and letter spacing. 6–8 steps is enough; a step that two screens use differently is two steps.
- Pick ratios on purpose: a tight scale (1.125–1.2) for dense app UI, a wider one (1.25–1.333) for marketing. Display sizes are where the brand shows; body sizes are where legibility wins.
- Line height: body 1.4–1.5, headings 1.1–1.25. Letter spacing tightens slightly as size grows; never track out lowercase body text.
- Weights: 2–3 per family. A weight used once is noise.
- Numbers that change or line up (totals, counts, prices, timers, tables) use tabular figures.
- Text scales with the system setting (Dynamic Type on iOS, font scale on Android, browser zoom on web) up to 200% without truncating meaning; design the largest size as a board, not an afterthought (`~/.claude/skills/ux/references/accessibility.md`).
- Fonts are licensed for app embedding and web (OFL or a written license); record the license in the brief.

## 2. Arabic and bilingual type

- Pair an Arabic face designed with or for its Latin partner (IBM Plex Sans Arabic with IBM Plex Sans; Readex Pro with Lexend), so weight, x-height and rhythm match in mixed lines.
- Arabic letterforms reach further above and below the line than Latin: give Arabic text its own line-height tokens (start about 10–20% taller and tune by eye on real strings), and check that mixed Arabic/Latin lines don't clip ascenders or marks. There is no standard ratio; the tuned value is a logged decision.
- Arabic often reads smaller at the same font size; compare real strings side by side and adjust the Arabic size step if needed, rather than shrinking Latin.
- No letter spacing on Arabic (it breaks the joins), no italics (Arabic has no italic; use weight), and no all-caps styles carried over from Latin.
- Digits: decide per product and log it. Egypt and Saudi locale data default to Arabic-Indic digits (٠–٩), while many Gulf and Egyptian consumer apps show Western digits. Offer a user setting where numbers matter, keep one choice per screen, and test bidi ordering of mixed digits, units and currency.
- Every type board is checked in Arabic with real copy, not lorem or machine-translated filler.

## 3. Spacing and grid

- One spacing scale on a 4 pt base (4, 8, 12, 16, 20, 24, 32, 40, 48, 64); nothing off-scale in components.
- Mobile: 16 pt screen margins (20 on large phones is fine if consistent), 8 pt between related items, 16–24 between groups. Group by proximity before reaching for dividers or cards.
- Web: a 12-column grid with fixed gutters, content max-width set per page type (reading 640–720 px, app panes wider), and breakpoints defined in the `Design System` doc.
- Tablets, foldables and Android windows of 600 dp and wider: Android 16 ignores orientation and resizability locks there, so every screen needs a wide layout (two panes, or a centered max-width), not a stretched phone layout.
- Density is a brand trait. Pick it once (airy, balanced, compact), write it in the brief, and keep it across screens.
- Edge to edge: on Android 15+ (enforced at target SDK 36) and iOS, content draws under the status and navigation bars; every screen respects safe areas and insets, and nothing tappable sits in the gesture areas.

## 4. Hierarchy and composition

- One primary action and one focal point per screen. Hierarchy comes from size, weight, position and space first; color last.
- Align to a few strong edges. Every element should line up with something; free-floating centering in app UI is a finding.
- Squint test on every board: the most important thing should still be the most visible when blurred.
- In RTL the layout mirrors (`~/.claude/skills/ux/references/accessibility.md` section 6); directional icons flip, while clocks, media controls and logos don't.

## 5. Icon system

- One icon library for the UI, chosen once and logged: matching stroke weight, corner style and metaphor set. Lucide or Phosphor for a line style; SF Symbols and Material Symbols only where the platform's own look is the goal.
- One size grid (16, 20, 24) with optical alignment; icons and text sit on the same baseline or center line.
- Custom icons follow `illustration.md` (24 px artboard, 20 px live area) and are drawn to match the chosen library's stroke and corners.
- Icon-only buttons need an accessible name and a 44 pt / 48 dp target; meaningful icons need 3:1 contrast (`color.md`).
