# Information architecture and navigation

Read before planning IA, a sitemap, a navigation model, or search, and when reviewing why users can't find something.

## Contents

1. Start from jobs
2. Methods
3. Mobile navigation
4. Web navigation
5. Search, filter and sort
6. Wayfinding and deep links

## 1. Start from jobs

- List the top jobs users hire the product for, ranked by frequency, from analytics if the product is live (PostHog events, screen views) and from the brief if not.
- The most frequent job is reachable from launch or the landing page in one tap or click. Count taps for the top 5 jobs and write them down; that number is what a new IA has to beat.
- Organize by the user's model, not the org chart or the database: "Lists" and "Family", not "Entities" and "Members table".
- Name sections with nouns users would search for, tested with them when the label is not obvious.

## 2. Methods

Pick by the question:

| Question | Method | Notes |
|---|---|---|
| What do we have? | Content and screen inventory | Every screen, its job, its traffic; prune before reorganizing. |
| How do users group things? | Open card sort | 15–20 people, 30–60 cards. [NN/g](https://www.nngroup.com/articles/card-sorting-definition/) |
| Does our proposed grouping work? | Closed card sort, then tree test | Tree test the text-only hierarchy with tasks: 50+ people for stable numbers, or 5–10 for a quick signal. [NN/g](https://www.nngroup.com/articles/tree-testing/) |
| Where would they tap first? | First-click test | A right first click predicts task success. |
| What do they use? | Analytics: top screens, paths, search terms with no result | Search logs show the words users actually use. |

When there's no budget for testing, do the inventory and the job ranking yourself and say in the decision that the IA is untested.

## 3. Mobile navigation

- **Tab bar** (bottom, 3–5 tabs): for top-level sections used often and in any order. Each tab keeps its own stack and remembers where the user was; tapping the active tab scrolls to top, then pops to root. Never hide the tab bar on top-level screens.
- **Stack**: drill-down within a section; the title says where you are, back says where you go.
- **Sheet**: a short task in context that the user returns from (pick, filter, quick add); detents for partial height. More than one step, or a form with a keyboard, is usually a full screen (`ux-flows.md`, Containers).
- **Modal full screen**: a self-contained task with its own start and end (compose, onboarding, checkout). Has explicit Cancel and Done.
- **Drawer / hamburger**: only for rarely used destinations (settings, help, account switching), never for frequent jobs; hidden navigation is used less.
- **Floating action button**: one primary create action per screen, Android-native; on iOS the create action usually lives in the nav bar or as a tab.
- **Gestures** are shortcuts, never the only path (`accessibility.md` section 2).
- Platform back must work everywhere: iOS swipe back from the left edge (right edge in RTL), Android system back and predictive back (`platform.md`).

## 4. Web navigation

- Top nav for up to 5–7 items; tabs at most 6; a sidebar for many grouped sections; a hamburger only for overflow, never as the primary desktop navigation.
- Sidebars group by job, collapse to icons with labels on hover or focus, and become a drawer under ~1024 px.
- Breadcrumbs for hierarchies deeper than two levels; the current page is not a link.
- The URL is state: filters, tabs, selection, sort and pagination survive refresh, back and forward, and a shared link.
- Progressive disclosure: show what most users need, put rare and advanced options behind an "Advanced" section, never hide destructive actions, prices, or what data is collected. [NN/g](https://www.nngroup.com/articles/progressive-disclosure/)
- Account, workspace or household switching sits in a fixed place (top of sidebar or avatar menu) and always shows which one is active.
- Marketing site: one primary call to action per page, repeated, with the same wording; nav limited to what helps a visitor decide.

## 5. Search, filter and sort

- Search when there are more than about 20 items or users know what they're looking for; browse when they don't.
- Search field visible (not behind an icon) when search is a top job; recent searches and suggestions on focus; results update as they type when fast, otherwise on submit.
- Match forgivingly: case, diacritics and Arabic letter variants (أ/إ/آ/ا, ى/ي, ة/ه) normalized; typos tolerated where the backend allows.
- No results: echo the query and the filters, offer to clear filters or broaden, and suggest close matches (`ux-flows.md`, Four kinds of empty).
- Filters show the applied state as removable chips with a count of results; "Clear all" when more than one is applied. On mobile, filters live in a sheet with an "Apply" that shows the result count; on web, apply immediately.
- Sort defaults to what users want most (recent first for activity, relevance for search) and the current sort is visible.
- Facet counts and filter options come from the data that exists; never offer a filter that returns nothing.

## 6. Wayfinding and deep links

- Every screen answers: where am I, how did I get here, where can I go. Titles match the label of what was tapped to get there.
- Deep links, push notifications, widgets and shortcuts land on the exact item with a sensible stack under it, so back goes somewhere meaningful, not out of the app.
- A deep link to something the user can't access (signed out, other household, deleted item, paywall) explains why and offers the next step; it never shows a blank screen or the home screen without a word.
- After sign-in or an upgrade interrupts a deep link, continue to the original destination.
