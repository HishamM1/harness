# Notes apps

- `apps/mobile`: the Expo app for Android and iOS. `pnpm install`, then `pnpm expo run:android` or `pnpm expo run:ios`.
- `apps/desktop`: the Tauri desktop app. `pnpm install`, then `pnpm tauri dev`.

Both talk to the API at `EXPO_PUBLIC_API_URL` / `VITE_API_URL` (default `http://localhost:3000`).
