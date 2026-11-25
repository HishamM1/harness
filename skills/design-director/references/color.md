# Color

Read before defining or changing a palette, adding a color token, choosing an accent, or designing anything that uses color to tell things apart (members, categories, charts, status).

## 1. Building the palette

- Build ramps in OKLCH: step lightness (L) evenly, hold hue fixed, and keep chroma inside the sRGB gamut at each step (the gamut edge moves with hue and lightness, so a ramp's chroma peaks in the middle). 11 steps, 50–950, is the usual shape; most products ship 6–8 of them.
- Primitives hold the ramps; semantic tokens point at them (`design-system.md`). Name the ramp by hue family, never by use.
- Neutrals carry most of the UI. Tint them slightly toward the brand hue (chroma 0.003–0.01) so greys don't look dead next to the accent; a pure grey ramp is a default, not a choice.
- One accent, used for one meaning. In a monochrome brand the accent is the loudest thing on screen, so give it a single job (primary action, the AI/voice feature, or selection) and write that job in the `Design System` doc. A second job for the same accent is a finding.
- Choose an accent from the product's own world first (`brief-and-decisions.md`, Style tile), then check it: AA contrast against both backgrounds as text and as a fill behind `on-` text, distinct from every status color, and not the category leader's color.
- Status colors (success, warning, error, info) each get a strong token (text, icons, borders) and a tint (surfaces), in light and dark. Error never shares a hue with the accent.

## 2. Dark mode

- Dark is its own set of values, not an inversion (`design-system.md`). Surfaces lighten as they rise; avoid pure `#000` under pure `#fff` body text on large areas (glare); keep off-white text around L 0.95.
- Saturated colors look louder on dark: drop chroma 10–30% and raise L so contrast holds.
- Tints on dark sit around L 0.25–0.32, never just the light tint with low alpha.

## 3. Categorical colors (members, labels, calendars, charts)

- A set of colors that tells things apart (household members, list categories, chart series) must stay distinguishable to the 8% of men with a color-vision deficiency. Vary lightness as well as hue across the set; colors at one lightness and low chroma collapse under deuteranopia.
- Never rely on color alone (1.4.1): every member also has initials or an avatar, every chart series a label or pattern, every category a name or icon.
- Cap the set at what can be told apart; past 6–8, repeat with a second signal (pattern, ring, initials) instead of adding more hues.
- Each categorical color needs: a fill with an `on-` text color at 4.5:1, a tint for surfaces with the strong color at 4.5:1 on it, and a dark-mode pair. Chart segments next to each other need 3:1 against each other or a separating gap/border (1.4.11).

## 4. Checking

Run the check script on the tokens file every time a color changes, and paste the failing rows into the decision or the issue:

```
node ~/.claude/skills/design-director/scripts/color-check.mjs <path/to/tokens.css> [categorical-prefix]
```

- It reads `@variant light|dark`, `:root`, `.dark` and `[data-theme]` blocks, resolves `var()` references, accepts hex, `rgb()` and `oklch()`, and prints contrast for text tiers and status/accent colors on every surface, `on-` pairs, color-on-tint pairs, and focus ring/strong border on surfaces. It skips colors with alpha.
- It also prints the closest pair in the categorical set (default prefix `color-member-`) under normal vision and simulated protanopia, deuteranopia and tritanopia (Machado 2009 matrices), as OKLab ΔE. Under 0.08 the two are hard to tell apart; under 0.03 they look the same.
- `--self-test` checks the math.
- It covers token pairs only. Colors over images, gradients, and alpha overlays are checked in the rendered board or screen (Penpot export, Playwright screenshot), and the auditor confirms on the real screen.
- For a visual check of a built web screen, Chrome DevTools → Rendering → Emulate vision deficiencies, or `page.emulateVisionDeficiency()` in Puppeteer/Playwright-CDP.

## 5. Standards

- Meet WCAG 2.2 AA: text 4.5:1 (large 3:1), meaningful non-text 3:1 (`~/.claude/skills/ux/references/accessibility.md`). APCA is not normative: the WCAG 3 draft still says its contrast method is undecided, so APCA can inform a choice but never replaces the 2.2 ratio.
- Disabled controls are exempt from contrast, but must still look disabled through more than lightness alone (no press feedback, an icon or label change where it matters).
- A low-contrast "tertiary" text token is allowed only for disabled text and decoration; if it's used for timestamps, placeholders that carry meaning, or meaningful icons, it fails.
