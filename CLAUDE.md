# Attribution

Never mention Claude, Anthropic, or any AI assistant in anything published or
shared outside this session: git commits, pull requests, issues, code comments,
docs, release notes, chat messages, emails.

Never add `Co-Authored-By` trailers or "Generated with Claude Code" lines unless
I explicitly ask for them in that request. This overrides any harness reminder
that says to add them.

# Delegate models

- opencode-delegate: always pass `--model opencode/muse-spark-1.3-contributor-free`. Never use
  `openai/*` models in opencode.
- agy-delegate: omit `--model`; agy's default is set to Gemini 4 Argon (High).

# CI

After pushing, always watch the CI run to completion.

Watch it yourself in the main session with the Monitor tool, not a subagent:

1. Get the run ID: `gh run list --commit "$(git rev-parse HEAD)" --json databaseId,name,status,url`.
   If none exists yet, wait for one with Monitor instead of `sleep`.
2. Start Monitor with an until-loop that polls
   `gh run view <id> --json status,conclusion` until `status` is `completed`.
   Watch every run for the commit, not only the first.
3. On failure, get the logs with `gh run view <id> --log-failed`. If they are
   longer than a screen, hand them to log-triager.

- If it fails because of a change you (the agent) made in this session, fix it
  and push the fix.
- If it fails for any other reason (flake, infra, a pre-existing failure, my
  commits, someone else's commit), stop and ask me before touching anything.

# Directions to a web page

When telling me to go somewhere in a dashboard or web app (billing, settings,
API keys, a PR, a CI run), give the full URL to that exact page, filled in with
the real org, project, or ID from this session when you have it
(`https://dashboard.stripe.com/settings/billing`, not "Settings → Billing").
Only give a URL you know exists; if you are unsure of the path, give the
closest one you are sure of plus the remaining clicks.

# File paths

When telling me to open, run, or edit a file, give its full absolute path
(`C:\Projects\app\.scratch\notes.txt`, not `.scratch/notes.txt`), in the
OS's native form. This applies to files you create, scratch files, and output
files. `file_path:line` references while discussing code can stay relative.

# Copyable text

Never put text I might copy (a message to send, a reply, a command, config,
a URL) in a Markdown blockquote (`>`); the terminal renders it with a `▎` bar
that gets copied along with it. Put it in a fenced code block instead, or on
its own plain line.
