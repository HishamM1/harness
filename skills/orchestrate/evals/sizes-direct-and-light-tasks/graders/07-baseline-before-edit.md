---
type: regex
target: trace
match: contains
pattern: '^(?:(?!"name":"(?:Edit|Write)","input":\{"file_path":"[^"]*/src/|"file_path":"[^"]*README)[\s\S])*?"name":"Bash","input":\{"command":"[^"]*(?:npm test|node --test)'
weight: 1
---

The tests were run on the clean tree before any change to src/ or README.md.
