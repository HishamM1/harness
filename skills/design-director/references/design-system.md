# Design system rules

Read before defining tokens or building components.

## Tokens

- Three tiers. **Primitives** (`blue-600`) hold raw values and are never used in components. **Semantic** tokens (`color-surface-info`, `color-text-danger`) say what a value is for and point to a primitive. **Component** tokens (`button-primary-bg`) sit on top when a component needs its own knob. Every semantic token resolves to a primitive.
- Name by purpose, never by look: `color-surface-info`, not `light-blue-bg`. A rebrand then changes primitives only.
- Status colors come in pairs: a strong token for icons, borders and text, and a weak one for surfaces. Yellow warning fails as text on white, so warning copy uses a darker text token.

## Type

One family, or two that are clearly distinct. A deliberate scale with set weights and spacing per step; headlines use the type treatment as part of the design. Body lines stay under about 80 characters on web.

## Dark mode

A parallel set of semantic tokens, not an inverted palette:

- Surfaces get lighter as they rise (shadows barely show on dark, so elevation is a surface shift or a border).
- Text has its own tiers (primary, secondary, disabled) tuned for dark backgrounds.
- The brand color usually needs a lighter tint to keep contrast.
- Borders and focus rings get their own dark tokens.
- Every component is checked in both modes.

## Components

- A component is ready when it has a visible focus state distinct from hover and pressed, a hit area of at least 44 pt / 48 dp (24 px on web), the accessible name annotated if it's icon-only, all its states (default, hover/pressed, focus, disabled, loading, error as they apply), its sizes, dark tokens, and a usage note saying when to use it and when not to.
- Replacing one: rename the old `[deprecated] <Name>`, write the replacement in its description, swap the instances, then delete it. Never delete a component that still has instances.
