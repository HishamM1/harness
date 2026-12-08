# Streak screen (kids app)

Ticket: BAT-142. Owner: Sara (PM). Target: next sprint.

## Goal

Get kids (6–10) to open the app every day.

## What the kid sees

- A big flame with the streak count ("12 days!").
- A day counts when the kid opens the app.
- If the kid misses a day, the streak resets to 0 and Bolt the mascot cries until they come back.
- Banner: "Get to 30 days to unlock the Super Smart badge!"
- At 30 days: the "Super Smart" badge and confetti.

## Family leaderboard

Below the flame, a ranking of all the kids in the family by current streak, highest first, with a crown on the top kid.

## Notifications

- Daily push at 8:00 pm to the kid's device: "Don't lose your streak! Bolt is waiting 😢". On by default.

## Data

- `GET /children/:childId/streak` returns `{ current, best, lastActiveDate }`.
- `GET /families/:familyId/leaderboard` returns kids sorted by `current`.
