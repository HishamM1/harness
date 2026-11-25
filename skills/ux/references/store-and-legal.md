# Store and legal rules that shape UX

Read before designing or reviewing a paywall, subscription, sign-in, account deletion, permission prompt, notifications, anything for children, or engagement mechanics (streaks, rewards, badges). These rules are requirements, not preferences: breaking them gets the app rejected or the company fined. Researched 2026-11; items marked **unverified** rest on secondary sources or search snippets and need a check before they decide a design. This is not legal advice: a design that depends on a legal reading gets reviewed by a lawyer, and the decision entry says so.

## Contents

1. Apple App Review
2. Google Play
3. Children's privacy
4. Engagement mechanics for minors
5. Subscriptions and cancellation
6. Accessibility law
7. Not yet covered

## 1. Apple App Review

Source: [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/).

- **3.1.2(c)** Before asking someone to subscribe, the paywall says clearly what they get for the price, plus the terms in Schedule 2 of the Developer Program License Agreement.
- **3.1.2(a)** Subscription periods are at least 7 days and work on all the user's devices.
- **3.1.1** Restorable purchases have a restore control. Bought credits or in-app currency never expire (matters for any reward currency a parent can buy).
- **5.1.1(v)** If users can create an account, they can delete it inside the app. Don't require sign-in unless the app has significant account-based features.
- **4.8** If the main sign-in is a third-party or social login, also offer an equivalent option that collects only name and email, lets the user hide their email, and doesn't track for ads without consent (Sign in with Apple qualifies). Apps using only their own account system are exempt.
- **5.1.1** Purpose strings say clearly and completely what the data is used for, and consent can be withdrawn easily. Never trick or force consent; offer an alternative path when a permission is declined.
- **4.5.4** Push notifications aren't required for the app to work; marketing pushes need opt-in and an opt-out in the app.
- **5.1.2(i)** Disclose where personal data goes, including to third-party AI services, and get explicit permission before sending it.
- **5.6.1** Ask for ratings only with the system API (`SKStoreReviewController` / `expo-store-review`); custom rating prompts are not allowed.
- **1.3 Kids Category** No external links, purchases or other distractions unless behind a parental gate; no personal or device data to third parties; no third-party analytics or ads (narrow exceptions).
- **5.1.4(a)** Apps primarily for kids use no third-party analytics or advertising; birthdate and parent contact only to comply with laws like COPPA and GDPR.
- **5.1.4(b)** A parental gate is not legal parental consent; treat them as two different things in the design.
- **5.1.4 / 2.3.8** An app outside the Kids Category doesn't use words or imagery in its name, icon, screenshots or description that suggest children are the main audience.

## 2. Google Play

- **Subscriptions** ([policy](https://support.google.com/googleplay/android-developer/answer/9900533)):
  - Price, billing period, auto-renewal, and whether a subscription is required are stated without extra steps.
  - Annual plans aren't shown only as a monthly price. An auto-renewing plan isn't labeled "Free Trial".
  - The dismiss control is visible, and the layout doesn't invite accidental subscribe taps.
  - Trials state their length, the price afterwards, that they convert automatically, and how to cancel before they do.
  - Cancelling is easy from account settings, e.g. a link to the Play subscription center.
  - From 2027-01-27, ongoing eligibility-based discounts also show the price after eligibility ends.
- **Account deletion** ([policy](https://support.google.com/googleplay/android-developer/answer/13327111)):
  - Users can delete the account and its data inside the app.
  - A web link also works without reinstalling the app. It names the app and explains any extra steps (e.g. cancel the subscription first).
  - Deletion covers the data declared in Data safety, and any retention is disclosed.
- **Families** ([policy](https://support.google.com/googleplay/android-developer/answer/9893335)):
  - Target age groups are declared, and all data collected from children is disclosed, SDKs included.
  - Child-directed apps send no advertising ID, IMEI or MAC, and don't request precise location.
  - Mixed-audience apps use a neutral age screen before any SDK not approved for children.
  - No personalized ads. Rewarded ads can be closed after 5 s.
  - Virtual coins are clearly different from real money.
  - Social features need an adult's action before a child can share personal information.

## 3. Children's privacy

- **US COPPA** (amended rule effective 2025-06-23; compliance required since 2026-04-22; [summary](https://www.finnegan.com/en/insights/articles/coppas-amended-rule-is-now-in-full-effect-what-operators-need-to-know.html), secondary source):
  - Get separate verifiable parental consent before sharing a child's data with third parties for anything not integral to the service. Targeted ads and AI training are not integral.
  - The privacy notice names the third parties that receive data and why, and includes a retention policy with deletion timeframes. Indefinite retention isn't allowed.
  - Biometric data (voice prints included) counts as personal information. This matters for voice features.
- **UK Age Appropriate Design Code** ([ICO](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/age-appropriate-design-a-code-of-practice-for-online-services/)): 15 standards. The ones that change UI:
  - High-privacy settings by default; geolocation off by default; data minimised.
  - Children's data isn't shared by default.
  - No nudges that push children to give more data or weaken privacy.
  - Parental controls and profiling handled transparently. **Unverified**: the exact wording of standards 11 (parental controls) and 13 (nudge techniques).
- **EU DSA Art. 28 minors guidelines** ([Commission, 2025-07-14](https://digital-strategy.ec.europa.eu/en/library/commission-publishes-guidelines-protection-minors)):
  - Minors' accounts are private by default.
  - Features that drive excessive use start off: streaks, autoplay, read receipts, push notifications.
  - Commercial practices don't exploit children's limited understanding (paid loot boxes, opaque virtual currencies).
  - Micro and small enterprises are excluded, so check whether the company qualifies before treating these as binding. Even then, they're the best available bar.

## 4. Engagement mechanics for minors

For a product used by children, build streaks, badges, rewards and notifications to these rules (from section 3 and `patterns.md` section 11):

- Streaks, reminders and push notifications for a child are off by default and controlled by the parent.
- A missed day never shames or punishes: no lost progress that took weeks to earn, no sad mascots. Prefer "weekly goals" or streaks that tolerate a missed day.
- No randomised paid rewards. Virtual currency, if any, is clearly not real money, and can't be bought by the child without a parental gate.
- Badges reward the behaviour the product exists for, not time spent in the app.
- No notifications to children at night or school hours, as set by the parent.
- Parents can see what the child sees and what data is kept, from the parent's own app.

## 5. Subscriptions and cancellation

- Store rules above apply first. On top of them:
- **California automatic renewal law** (as amended from 2025-07-01, [summary](https://btlaw.com/en/insights/alerts/2025/california-expands-automatic-renewal-law-new-requirements-now-in-effect)):
  - Get express consent to the renewal terms and keep proof of it.
  - Users can cancel through the same channel they used to sign up.
  - Send an annual reminder with the amount, frequency and how to cancel. The law covers free-to-paid conversions.
- **US FTC click-to-cancel rule**: vacated by the Eighth Circuit on 2025-07-08 ([summary](https://www.fenwick.com/insights/publications/eighth-circuit-vacates-ftcs-click-to-cancel-rule)); not in force. **Unverified**: reports of new FTC rulemaking in 2026. Design to it anyway: "cancel as easily as you subscribed" is already in `patterns.md` section 6 and the store rules.

## 6. Accessibility law

- **European Accessibility Act**: covers e-commerce, banking, e-books, ticketing and some transport and telecoms services ([Commission](https://commission.europa.eu/strategy-and-policy/policies/justice-and-fundamental-rights/disability/union-equality-strategy-rights-persons-disabilities-2021-2030/european-accessibility-act_en)).
- **Unverified** (search snippets only): it applies from 2025-06-28, against EN 301 549 (WCAG 2.1 AA for web content), and microenterprises providing services are exempt.
- A paid subscription purchased in the app may count as e-commerce. Our bar, WCAG 2.2 AA (`accessibility.md`), already exceeds 2.1 AA, so the design rule doesn't change. Only the legal exposure does.

## 7. Not yet covered

Research these before a design depends on them:

- Egypt's Personal Data Protection Law, and UAE and Saudi data protection law, especially for children's consent and cross-border transfer.
- EU cancellation and withdrawal rules.
- The EU Digital Fairness Act proposal on dark patterns.
- Apple's age-rating and age-assurance changes.
- Google Play runtime-permission policy text.
