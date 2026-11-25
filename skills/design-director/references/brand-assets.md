# Shipping brand assets

Read before designing or handing off anything the stores, the OS or other apps show: app icons, splash, store listings, widgets, notifications, Live Activities, favicons, share images, email. Check the platform pages linked here before a round; these specs change with each OS release.

## 1. App icon

- One concept that survives at 29 pt and on a busy wallpaper: a single bold shape, no text beyond one or two letters, no photo, no fine lines. Test it at real size among 7 real neighbouring icons before it's settled.
- **iOS 26+ (Liquid Glass)**: a layered icon built in Icon Composer: one opaque, full-bleed background (solid or gradient) and 1–3 foreground layers, as SVG or PDF where possible. 1024×1024 master, square, unmasked; the system rounds the corners. Don't bake in highlights, shadows, blur or glass; the system adds them. Six appearances: default, dark, clear light, clear dark, tinted light, tinted dark. The system generates any you skip, usually badly, so design all six. Alternate icons need their own variants. [HIG app icons](https://developer.apple.com/design/human-interface-guidelines/app-icons), [Icon Composer](https://developer.apple.com/icon-composer/)
- **Expo**: SDK 54+ takes the Icon Composer `.icon` folder at `ios.icon`; the PNG route (`ios.icon: { light, dark, tinted }`, 1024², no transparency) still works but has no clear appearance. [Expo app icons](https://docs.expo.dev/develop/user-interface/app-icons/)
- **Android adaptive**: 108×108 dp canvas with foreground and background layers; the glyph sits inside the central 66 dp (at least 48 dp); the outer 18 dp per side is for masks and motion. Add a single-color `monochromeImage` for themed icons (Android 13+); Android 16 QPR2 auto-themes apps that don't, so always supply it. Check circle, squircle and rounded-square masks. [Adaptive icons](https://developer.android.com/develop/ui/views/launch/icon_design_adaptive)
- **Play Store**: 512×512 32-bit PNG, up to 1 MB; feature graphic 1024×500, JPEG or 24-bit PNG, no alpha. [Play graphic assets](https://support.google.com/googleplay/android-developer/answer/9866151)
- Keep the icon's source layers and every export on the Penpot `Brand` page.

## 2. Launch and splash

- The splash is the icon's glyph centered on the app's background color, light and dark, nothing else: no tagline, no spinner, no animation that delays the first screen. It should look like the app's first frame, so the hand-off is invisible.
- Android 12+ uses the system splash (icon in a circle, 240 dp with a 160 dp safe area); design the glyph to fit it.

## 3. Store listing

- Screenshots tell one story in 3–5 frames: the job, the signature moment, sharing with the household, the voice feature. Each frame has one short headline in the brand voice, and real app screens (no fake features).
- Make a localized set per market. Arabic sets are mirrored RTL with Arabic headlines in the Arabic type, and screens showing the Arabic UI, not the English UI with translated captions.
- Sizes: check the current App Store Connect and Play Console requirements for the largest iPhone, iPad (if supported), phone and tablet classes at the time of the round.
- Preview video optional; if made, it shows real UI, is silent-safe with captions, and runs under 30 s.

## 4. Widgets

- iOS: widgets may render in accented mode (tinted and clear Home Screen looks): opaque images turn single-tone, backgrounds become glass or tint. Design each widget for full color and accented: mark accent groups (`widgetAccentable`), keep full-color images for real media only, and don't rely on the widget background color. [Accented rendering](https://developer.apple.com/documentation/widgetkit/optimizing-your-widget-for-accented-rendering-mode-and-liquid-glass)
- Android: design each size the widget supports, light and dark, with the system corner radius and dynamic color where the platform offers it; the preview image in the picker matches the real widget. [Widget design](https://developer.android.com/design/ui/mobile/guides/widgets)
- One job per widget, readable at a glance, tappable to the exact place in the app. Every widget has an empty and a signed-out state.

## 5. Notifications and Live Activities

- Android small icon: a single-color glyph on transparency (the system tints it); the full-color icon shows up as a white blob. Confirm current rules on the `setSmallIcon` reference before handing off.
- Notification copy follows `~/.claude/skills/ux/references/content.md`: who did what, in one line, actionable. Group household activity rather than one notification per item.
- Live Activities (iOS), only for something with a clear start and end (a shopping trip in progress, a timer): compact, minimal, expanded and Lock Screen presentations are all required; StandBy shows the Lock Screen view at 2×. [HIG Live Activities](https://developer.apple.com/design/human-interface-guidelines/live-activities)

## 6. Web and email

- Favicon set: SVG favicon (with a dark-mode media query inside), 32 px PNG fallback, 180 px Apple touch icon, and a 512 px maskable PWA icon if the site has a manifest.
- Social share image 1200×630 per key page: brand, a headline, and nothing that needs zooming.
- Email header and footer in the brand's type and colors, readable with images blocked, and tested in dark-mode mail clients.

## 7. Hand-off

Every asset in the hand-off issue lists file, size, format, where it goes in the repo, and which appearances or locales it covers. Moving assets into the repo needs the user's OK (SKILL.md).
