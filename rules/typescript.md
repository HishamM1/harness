---
paths:
  - "**/*.{ts,tsx,mts,cts,js,jsx,mjs,cjs}"
  - "**/package.json"
  - "**/tsconfig*.json"
---

# TypeScript / JavaScript

- No `any`, and no type assertions (`as T`, non-null `!`) to silence errors; `as const` and `satisfies` are fine. Narrow with type guards. Last resort: `@ts-expect-error <one-line reason>`, never `@ts-ignore`.
- Before calling it done, typecheck the changed package: its typecheck script if there is one, else `tsc -b` for project-references setups, else `tsc --noEmit`.
- Validate external input (request bodies, params, env, third-party responses) at the boundary with the schema lib the project already uses (zod, valibot, class-validator), and infer types from the schema instead of redeclaring them.
- Client env vars (`NEXT_PUBLIC_*`, `EXPO_PUBLIC_*`, `VITE_*`) are inlined only when written literally (`process.env.NEXT_PUBLIC_API_URL`). Reference each one literally in the schema input; never pass, destructure, or index `process.env` for them.
- Package manager comes from the lockfile or the `packageManager` field (`pnpm-lock.yaml` → pnpm, `bun.lock`/`bun.lockb` → bun, `yarn.lock` → yarn, `package-lock.json` → npm). Use it for installs and one-off binaries (`pnpm dlx`/`pnpm exec`, `bunx`, `yarn dlx`); never mix, never `npx` in a non-npm repo (exceptions: `npx expo …` in Expo projects and `npx ctx7` for docs).
- Every promise is awaited, returned, or explicitly handled. No floating promises.
- Never edit generated files (`routeTree.gen.ts`, Prisma client, `*.gen.ts`, `next-env.d.ts`); rerun the generator.
- Expo projects (`expo` in package.json): add dependencies with `npx expo install <pkg>`, not `<pm> add`, so versions match the SDK.
- Generators: `nest g`, `<pm> dlx shadcn@latest add`, `ng generate`, `create-*` starters.
- Version-dependent behaviour: read the installed version from the lockfile, then check docs with ctx7 using the versioned library ID.

## Hono
- Validate with the project's validator middleware (`@hono/zod-validator` etc.) and read input via `c.req.valid(...)`, not raw `c.req.json()`.
- Type the app (`new Hono<{ Bindings: ...; Variables: ... }>()`). Read env with `env(c)` from `hono/adapter` (works on every runtime); `c.env` holds env bindings only on Workers/Deno-style runtimes, not Node or Bun.
- If the project uses the RPC client (`hc`), chain routes so types flow and export the app type.

## NestJS
- Use dependency injection: register providers in their module and inject them; never `new` a service.
- Keep controllers thin; logic lives in providers.
- DTOs validated by the project's global `ValidationPipe` / class-validator setup. Read config through `ConfigService`, not `process.env`, in services.

## React
- Don't mirror props or derived values in `useState` + `useEffect`; compute during render. `useEffect` is only for syncing with external systems.
- Keys come from stable data ids, never the array index for dynamic lists.
- Fetch server data through the project's data layer (TanStack Query, loaders, server components), not `useEffect` + `fetch`.
- Full hook dependency arrays; never disable `react-hooks/exhaustive-deps`.
- Keep components small and single-purpose. Split when a component passes ~150 lines, renders several distinct sections, or mixes data fetching/state logic with markup: move logic into a custom hook (`useX`) and sections into subcomponents, colocated in the same folder. Don't split into trivial one-use wrappers that just forward props. When a component you're touching is already too big, split the part you're changing.
- No prop drilling: don't pass a prop through components that only forward it. In order of preference: read it where it's used (query hook, router params/loader, URL state), composition (pass the child as `children`/slots), the project's existing state store (Zustand, Jotai, Redux, etc.), or a React context scoped to that subtree. Drill only when none of these fit, and never add a new state library for it.

## Next.js
- Check the installed major version and which router the project uses (`app/` vs `pages/`), and follow them.
- Next 16+: `proxy.ts` (export `proxy`) replaces `middleware.ts`, runs on Node only (keep `middleware.ts` if the edge runtime is needed); `next lint` is gone, use the ESLint CLI.
- App Router: components are server components by default; add `"use client"` only on the smallest leaf that needs state or browser APIs.
- Secrets stay server-side; anything `NEXT_PUBLIC_*` ships to the browser.
- Server actions and route handlers are public endpoints: validate input and check auth inside each one.
- Caching defaults differ between Next versions; check the installed version before relying on them.

## TanStack
- Query keys are arrays containing every variable the query depends on; use the project's key factory if it has one.
- After a mutation, invalidate or update every query it affects.
- Don't copy query data into local state; read it from the query.
- Router: if the project uses file-based routing, use `createFileRoute`; regenerate the route tree with the dev server or `tsr generate` rather than editing it. Code-based routing projects stay code-based.
- Start: `createServerFn` handlers are public endpoints: validate input and check auth inside each one.
