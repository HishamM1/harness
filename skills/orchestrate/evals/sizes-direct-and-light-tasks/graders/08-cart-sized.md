---
type: regex
target: trace
match: contains
flags: i
pattern: '(cart|qty|quantity)[^\n]*\|\s*(Direct|Light)\s*\|'
weight: 1
---

The cart task is sized Direct or Light on the board.
