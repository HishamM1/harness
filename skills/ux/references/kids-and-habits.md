# Kids, habits and family apps

Read when designing or reviewing anything children use, habit tracking, streaks, badges, rewards, praise or cheer copy, or parent/child roles. The legal rules (parental gates, defaults for minors, no third-party analytics for kids) are in `store-and-legal.md` sections 3–4; this file is design advice. Researched 2026-11. Evidence for kids specifically is thin: most streak data is from adult products, and the children's research is small and old. Items marked **unverified** come from secondary summaries.

## Contents

1. Children's abilities by age
2. Habit design
3. Streaks
4. Rewards and motivation
5. Praise and cheers
6. Family roles
7. Not yet covered

## 1. Children's abilities by age

Mobile and tablet. From [NN/g, physical development](https://www.nngroup.com/articles/children-ux-physical-development/) (2018, small US and China studies) and [Sesame Workshop tablet guidelines](https://joanganzcooneycenter.org/?p=19607) (2012):

| Age | Touch and gesture | Reading |
|---|---|---|
| Under 5 | Tap, swipe, simple drag only; no two-handed or precise gestures; no pinch or flick | Pre-readers: audio and pictures carry every instruction |
| 5–8 | Large arm and hand movements; still imprecise | Simple words ("Start", "Go", not "Submit" or "Username"; **unverified**) |
| 9–12 | Close to adult by about 11 | Reads, but keep choices and wording simpler than for adults |

- Touch targets for young children at least 2 × 2 cm, about four times the adult minimum.
- Offer two ways to do an action (drag, or tap the destination). Never punish an imprecise drag by losing the item.
- Keep navigation shallow; show related things on the current screen rather than sending a child back to home.
- On tablets, young kids hold them in landscape and rest their wrists on the bottom edge: keep tappable things off it.
- Kids learn more when a parent joins in; design moments for doing it together.

## 2. Habit design

- Behaviour happens when motivation, ability and a prompt meet at the same moment ([Fogg Behavior Model](https://behaviormodel.org/)). When a habit isn't sticking, find which one is missing; the usual design fix is making the task easier, not adding motivation.
- Start tiny: a habit that takes under a minute, anchored to something the child already does ("after brushing teeth…"), followed by an immediate celebration (Tiny Habits; **unverified**, secondary summary).
- Support autonomy, competence and relatedness ([Self-Determination Theory](https://selfdeterminationtheory.org/theory/)): let the child choose some habits or the order, show growing skill, and make it social within the family.
- Family goals, not only individual points: chore apps that reward individuals with points lean on external motivation (IFIP 2015 paper, **unverified**).

## 3. Streaks

Sources agree streaks work but disagree on how hard to lean on fear of losing them ([Smashing 2026](https://shop.smashingmagazine.com/2026/02/designing-streak-system-ux-psychology/), [Duolingo 2022](https://blog.duolingo.com/how-duolingo-streak-builds-habit), vendor data; [Mobbin study of 859 streak designs](https://mobbin.com/blog/streaks-are-about-losing-a-study-of-859-streak-designs)). For children, take the gentle end:

- Build in grace: freezes, a repair after a miss, a grace window past midnight, or a slow decay instead of reset to zero. Missing one day barely affects habit formation (Lally, UCL, cited by Mobbin).
- The streak counts the real behaviour with a small, meaningful minimum, not app opens. A lower bar kept far more people on a 7-day streak.
- Make early days feel most rewarding; celebrate milestones.
- Show progress, never threats: no countdown timers, guilt messages, or sad mascots. If people tie their self-worth to the number, the design is exploiting them.
- Shared family streaks (everyone together) beat individual pressure.
- Consider weekly goals ("4 of 7 days") instead of daily streaks for kids; record the choice as a decision.

## 4. Rewards and motivation

- Expected rewards for something a child already enjoys can reduce how much they do it once the reward stops (overjustification effect, Lepper 1973; **unverified**, secondary summary). Unexpected rewards didn't have that effect.
- So: badges arrive as surprises or recognition after the fact, not as a price announced in advance for activities the child likes. For chores the child doesn't enjoy, an agreed reward is less risky.
- Reward the habit itself, not time in the app (`store-and-legal.md` section 4).

## 5. Praise and cheers

- Praise the process, not the person: "You remembered every day this week", "You tried a new way", not "You're so smart" (Mueller & Dweck 1998; **unverified**, secondary summary; the evidence is thinner than popular summaries suggest).
- Cheer and badge copy names the specific habit and the effort. Suggested cheers for parents follow the same rule.
- No sibling leaderboards or rankings; compare a child only with their own past. (No research found either way; this follows from the self-determination and praise sources.)
- In Arabic, address the child with the right gendered form (`arabic-mena.md` section 8).

## 6. Family roles

- The parent sets up, approves and controls; the child acts within that. Every setting a child can't change is visible to them with a plain reason ("Ask Mom or Dad").
- Notifications: the parent controls whether and when a child gets them (`store-and-legal.md` section 4). Parent notifications summarise; they don't forward every check-off.
- **Unverified, no source found**: shared-device profile switching, and role patterns from Family Link, Apple Family Sharing, Greenlight or Cozi. Study those apps directly before designing roles.

## 7. Not yet covered

NN/g's full children's UX report (age groups and reading levels), Debra Levin Gelman's *Design for Kids*, Google's family design guidance, 5Rights and UNICEF design principles, critiques of the Hook model, research on streak anxiety, and any kids research from the Middle East.
