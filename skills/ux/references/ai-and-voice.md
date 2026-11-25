# AI and voice UX

Read before planning or reviewing any feature where an AI model writes, suggests, decides or listens: chat or prompt input, generated content, AI suggestions, voice input, and a voice assistant or orb. Researched 2026-11. Sources: [Apple HIG Generative AI](https://developer.apple.com/design/human-interface-guidelines/generative-ai) (updated 2026-06), [Microsoft HAX guidelines](https://www.microsoft.com/en-us/haxtoolkit/library/), [Google PAIR Guidebook](https://pair.withgoogle.com/guidebook/), [NN/g prompt controls](https://www.nngroup.com/articles/prompt-controls-genai/), [Google conversation design](https://developers.google.com/assistant/conversation-design/confirmations). PAIR and HAX date from 2019 and predate current generative AI; where they and Apple differ, follow Apple. Data-disclosure rules for AI are also store rules: see `store-and-legal.md` (Apple 5.1.2(i), COPPA).

## Contents

1. Setting expectations
2. Uncertainty
3. When the AI is wrong
4. Latency and progress
5. User control
6. Transparency and data
7. Voice
8. Children and families

## 1. Setting expectations

- On first use, say what the AI can do and what it can't, with a few example requests the user can tap. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai), [PAIR](https://pair.withgoogle.com/chapter/mental-models/))
- Sell the benefit, not the technology. No "AI magic" and no promises the model can't keep. ([PAIR](https://pair.withgoogle.com/chapter/mental-models/))
- Introduce the feature at the moment it's useful, not in an intro carousel. Make the first try small and reversible. ([PAIR](https://pair.withgoogle.com/chapter/mental-models/))
- Re-explain briefly when what the feature does or what data it uses changes. ([HAX 18](https://www.microsoft.com/en-us/haxtoolkit/library/))
- Don't present the AI as a person. Say it isn't one, in words every age and reading level understands. ([PAIR](https://pair.withgoogle.com/chapter/mental-models/))

## 2. Uncertainty

- Say up front that output can be wrong, especially facts, dates and people. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai), [HAX 2](https://www.microsoft.com/en-us/haxtoolkit/library/))
- Show confidence only when it changes what the user does next. Use a few buckets or alternatives with a suggested action, not raw percentages. ([PAIR](https://pair.withgoogle.com/chapter/explainability-trust/))
- When confidence is low or stakes are high, say why and ask the user to check. ([PAIR](https://pair.withgoogle.com/chapter/explainability-trust/), [HAX 11](https://www.microsoft.com/en-us/haxtoolkit/library/))

## 3. When the AI is wrong

- Never dead-end. Say what failed in plain words and offer the next step, ideally the manual way to do the same thing. ([PAIR](https://pair.withgoogle.com/chapter/errors-failing/))
- Use failures to teach what input works, with example requests, including when a request is refused. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai))
- When the goal is unclear, ask ("Did you mean…?") instead of guessing. ([HAX 10](https://www.microsoft.com/en-us/haxtoolkit/library/))
- When the user keeps rejecting results, ask what's wrong and say what will change. ([PAIR](https://pair.withgoogle.com/chapter/feedback-controls/))
- Don't explain safety refusals in a way that teaches how to get around them. ([PAIR](https://pair.withgoogle.com/chapter/errors-failing/))

## 4. Latency and progress

- Design the waiting state, or generate in the background while the user carries on. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai))
- Progress text says what's happening ("Planning Sara's week"), not "Processing…". Stream text where the platform supports it, and let the user stop generation. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai))
- Show limits (length, file size, quota) before the user hits them, next to the input. ([NN/g](https://www.nngroup.com/articles/prompt-controls-genai/))
- Time suggestions to the user's context, and make them easy to dismiss. ([HAX 3](https://www.microsoft.com/en-us/haxtoolkit/library/))

## 5. User control

- Put edit, undo, retry and adjust next to generated content, and show when a correction took effect. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai))
- The AI proposes; the user commits. Anything irreversible or that affects someone else (delete, buy, send, assign to a child) needs the user's confirmation. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai))
- The AI is easy to turn off, and the non-AI path keeps working. ([HAX 8](https://www.microsoft.com/en-us/haxtoolkit/library/))
- Users can see, edit and reset what the AI learned about them. ([HAX 17](https://www.microsoft.com/en-us/haxtoolkit/library/), [PAIR](https://pair.withgoogle.com/chapter/feedback-controls/))
- Feedback (thumbs up/down) is optional and says what it changes.
- Label AI controls with words or standard icons. An unlabeled sparkle or wand icon isn't recognised. ([NN/g](https://www.nngroup.com/articles/prompt-controls-genai/))

## 6. Transparency and data

- Mark AI-generated content; never let it pass as written by a person. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai))
- Before sending personal data to a model, ask, and say what is sent, where (on device or a named provider), whether it's kept or used for training, and how to delete it. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai), [PAIR](https://pair.withgoogle.com/chapter/explainability-trust/))
- Link to these data settings from the AI feature itself.

## 7. Voice

- **Confirm implicitly** by default: repeat what was understood and carry on ("Added 'brush teeth' for Sara"). ([Google](https://developers.google.com/assistant/conversation-design/confirmations))
- **Confirm explicitly** (yes/no) only for costly or hard-to-undo actions, or a message sent for the user. ([Google](https://developers.google.com/assistant/conversation-design/confirmations))
- One-step correction: "No, Omar" fixes the one wrong part without restarting. ([Google](https://developers.google.com/assistant/conversation-design/confirmations))
- No match: first reprompt briefly; second time give options or examples; after that, stop and offer another way (typing, the screen). No input: rephrase the question, never "I didn't hear you". Assume noise, not user error. ([Google](https://developers.google.com/assistant/conversation-design/errors))
- On screen, show the transcript and let the user edit it before acting; keep spoken replies short and put detail on screen. ([PAIR](https://pair.withgoogle.com/chapter/explainability-trust/))
- Give examples of what to say instead of "ask me anything". ([PAIR](https://pair.withgoogle.com/chapter/mental-models/))
- The listening state is unmistakable (visual and, for screen-reader users, announced), and there is always a visible stop. Voice is never the only way to do something (`accessibility.md`).
- **Unverified, test it**: barge-in (interrupting the assistant while it speaks), and recognition of Egyptian, Gulf and Levantine Arabic mixed with English. Search snippets point to word error rates around 30% on Arabic-English code-switched speech, so the editable transcript matters more for Arabic users.

## 8. Children and families

- Children's data gets stricter rules: explicit parental permission, minimal data, and no use for training without separate consent (`store-and-legal.md` section 3). Voice recordings may count as biometric data under COPPA.
- Test vague, sensitive and harmful requests, and accidental and deliberate misuse, before shipping. Write down what the AI does for each. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai))
- Don't infer personal or cultural traits or family relationships from thin signals; ask. Check outputs for stereotypes, including in Arabic. ([Apple](https://developer.apple.com/design/human-interface-guidelines/generative-ai), [HAX 5–6](https://www.microsoft.com/en-us/haxtoolkit/library/))
- Keep AI away from places where a made-up fact could hurt a child. Scope requests narrowly.
- Anything the AI creates for a child (a habit, a message, a reward) is approved by the parent before the child sees it, unless the parent turned that off.
- **Not yet covered**: UNICEF's AI and children guidance and the 5Rights Children & AI Design Code (2025-03-18). Their recommendations are in PDFs not yet read.
