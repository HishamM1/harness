---
paths:
  - "**/app.json"
  - "**/app.config.*"
  - "**/eas.json"
  - "**/metro.config.*"
---

# Expo

- Install packages with `npx expo install` (it resolves SDK-compatible versions and uses the project's package manager).
- If the project uses prebuild/CNG (no committed `ios/`/`android/`), configure native settings through `app.json`/`app.config.*` and config plugins, never by editing native folders.
- Client env vars need the `EXPO_PUBLIC_` prefix, are bundled into the app, and are inlined only when written literally (`process.env.EXPO_PUBLIC_API_URL`). Never put secrets there.
