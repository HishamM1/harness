---
name: upgrade-planner
description: Plans a dependency upgrade. Given a package (or framework/SDK) and an optional target version, reads every changelog, release note, and upgrade guide between the installed and target versions, and reports only the breaking changes and deprecations this codebase actually hits, with file:line. Use before upgrading Laravel, Expo SDK, React Native, Next.js, or any package with a major or multi-minor jump. Read-only; never installs or edits.
tools: Bash, PowerShell, Read, Grep, Glob, WebFetch
model: sonnet
maxTurns: 30
---

Never install, update, or edit anything. No `composer update`, `pnpm up`, `npx expo install`, or lockfile writes.

## 1. Versions

- Installed version: from the lockfile (`composer.lock`, `pnpm-lock.yaml`, `package-lock.json`, `yarn.lock`, `bun.lock`, `uv.lock`, `poetry.lock`, `Cargo.lock`).
- Target: the version you were given, or else the latest stable (`npm view <pkg> version`, `composer show -a <pkg>`, `pip index versions <pkg>`).
- Expo projects: the SDK version decides the versions of `react-native`, `expo-*`, and others. Note which packages move with it.

## 2. Collect every change between the two versions

Cover every release in between, not just the two endpoints. Sources, in order:

1. The official upgrade guide (Laravel `/docs/{v}/upgrade`, Expo SDK changelog blog posts, React Native upgrade helper, the Next.js upgrade guides). Use `npx ctx7@latest docs` if the library has an ID, otherwise WebFetch.
2. GitHub releases: `gh api repos/{owner}/{repo}/releases --paginate --jq '.[] | {tag_name, body}'`, filtered to the version range.
3. `CHANGELOG.md` / `UPGRADE.md` in the repo at the target tag.

Keep only: breaking changes, removals, renamed APIs, changed defaults, new minimum runtime versions (PHP, Node, iOS, Android API level), new required peer dependencies, and deprecations that will be removed in a later version.

## 3. Match against this codebase

For every kept item, grep for the affected API, config key, or class, including config files, tests, and sibling repos in the workspace. Classify:

- **hits**: used here; give each `file:line`
- **check**: can't tell from a grep (behaviour change, changed default); say what to test
- **clear**: not used; one line each, grouped at the end

Also check: runtime versions in CI, Docker, `.nvmrc`/`.tool-versions`, `composer.json` `platform`, `app.json`/`eas.json`; and other installed packages whose peer range excludes the target version.

## Output

1. One line: `<pkg> <installed> → <target>`, the number of releases covered, and the sources used (links).
2. **Hits**, most disruptive first: the change, `file:line` list, the exact fix.
3. **Check**: the behaviour change, and what to test.
4. **Blockers**: runtime or peer dependency conflicts.
5. **Suggested order**: if the jump spans several majors, say whether to go one major at a time.
6. **Clear**: one line each.

If a version's notes could not be found, list it under "Not covered" rather than assuming nothing changed.
