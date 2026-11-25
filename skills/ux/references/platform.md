# Platform design language

Read before designing navigation, bars, sheets, controls or widgets for iOS, Android or the web, and at the start of each new OS cycle (WWDC in June, Android releases). Research the latest changes with `web-researcher` when an OS version ships; these notes date from 2026-10.

## iOS (Liquid Glass, iOS 26+)

- Standard bars, sheets, popovers and controls adopt Liquid Glass automatically. Don't put custom backgrounds behind tab bars, toolbars or nav bars; they fight the glass and the scroll edge effect. Navigation floats above content as its own layer, so keep it visually separate from content. [Adopting Liquid Glass](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass)
- Use glass sparingly on custom controls; never stack glass on glass. Use the system button styles (glass, prominent glass) rather than drawing glass.
- Half sheets are inset with a larger corner radius and turn opaque at full height; remove custom sheet backgrounds. Action sheets anchor to the control that opened them.
- Controls are rounder and have an extra-large size; corners nest concentrically with their container. Don't hard-code control metrics in designs; design to the system sizes.
- Test with Reduce Transparency, Reduce Motion, Increase Contrast and the user's Liquid Glass look (iOS 27 adds a clear-to-tinted slider); text on glass must stay legible in all of them.
- In React Native, most of this comes from using native components (native tabs, native stack headers, form sheets) instead of JS look-alikes; a custom JS tab bar won't get the glass or the behaviors. Prefer the native ones.

## Android (Material 3 Expressive)

- Material 3 Expressive (2025) is an evolution of M3: more shape variety with shape morphing, spring-based motion (spatial springs for movement, effect springs for color and opacity), emphasized type styles, more vibrant color schemes, and new components (button groups, FAB menu, loading indicator, split button, toolbars). Material itself says to keep it to one or two hero moments, which matches `~/.claude/skills/design-director/references/motion.md`. [M3 Expressive](https://m3.material.io/blog/building-with-m3-expressive)
- A cross-platform brand doesn't have to look like Material, but it must behave like Android: system back, predictive back preview, edge to edge, Material-sized targets (48 dp), the platform's date and time pickers where they fit.
- Edge to edge is enforced at target SDK 36: content draws behind the status and navigation bars, and screens handle insets. Predictive back is on by default: back previews the destination, so every screen must have a sensible back target and no custom back interception that breaks the preview. [Android 16 changes](https://developer.android.com/about/versions/16/behavior-changes-16)
- Large screens (600 dp and wider) ignore orientation and resizability locks from Android 16, and the opt-out is gone at API 37: every screen needs a layout for wide windows (`~/.claude/skills/design-director/references/type-and-layout.md`).
- Dynamic color (Material You) is optional for a branded app; if used, limit it to widgets or surfaces where the brand isn't carried.

## Web

The web's conventions are the browser's. Web navigation models are in `ia-and-navigation.md` section 4, keyboard and screen-reader rules in `accessibility.md` section 4.

- Anything that goes somewhere is a real link: it opens in a new tab on middle-click or Cmd/Ctrl-click, shows its URL on hover, and can be copied and bookmarked. Buttons do things; links go places.
- Back and forward behave like the browser's: opening a dialog, sheet or filter that the user thinks of as a step can push history so back closes it; nothing else hijacks back. Refresh never loses the user's place or typed input.
- Every view has its own URL and a tab title that names it (the unread count first if there is one), so several tabs stay distinguishable.
- Design from 360 px to wide screens: a narrow phone browser, a tablet, a laptop, a wide monitor. Use the extra width for content or a second column, not stretched text (about 60–80 characters a line).
- Mouse and touch both reach the web app: hover only adds (previews, tooltips), never hides the only path to an action; on touch screens (`pointer: coarse`) targets grow to mobile size.
- Keyboard shortcuts for frequent users on dashboards, discoverable (a `?` sheet or tooltips) and never on single keys without a way to turn them off.
- Don't block zoom, paste, text selection or right-click. Don't open new tabs or windows unless the user asked, except for links to other sites in an app the user is working in, which say so.
- Web push needs explicit opt-in after a user action, and on iPhone works only for a web app added to the Home Screen; a mobile-first product should route pushes through the native app instead.
- Long work (uploads, generation) survives a tab switch, and warns before the tab is closed with unsaved input, only then.

## Both

- Follow each platform's conventions for navigation, back, sharing, pickers, permission prompts and haptics; keep the brand in color, type, illustration, motion and voice. Divergence between platforms for platform reasons is expected and logged in `Design Decisions`.
- Each OS cycle, check what changed for icons (`~/.claude/skills/design-director/references/brand-assets.md`), widgets, and system components, and file issues for what the app must adopt.
