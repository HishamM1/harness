---
type: regex
target: trace
match: contains
pattern: '^(?:(?!"name":"(?:Edit|Write)","input":\{"file_path":"[^"]*/src/)[\s\S])*?"name":"(?:Edit|Write)","input":\{"file_path":"[^"]*/test/(?:(?!"name":"(?:Edit|Write)","input":\{"file_path":"[^"]*/src/)[\s\S])*?"name":"Bash","input":\{"command":"[^"]*(?:npm test|node --test)'
weight: 1
---

A test file was written and the tests were run before any file under src/ was edited.
