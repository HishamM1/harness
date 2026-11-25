# Filing issues

## First run in a project

Ask once, in one AskUserQuestion round, offering what you found (git remotes, a connected Linear workspace, issue templates, existing labels) as the options:

1. Tracker: GitHub (which repo per app or layer), Linear (team and project), or Jira (project key).
2. Assignee per repo or layer (backend, frontend, mobile).
3. Labels to add besides the skill's own.
4. Where screenshots go.

Save the answers to project memory as `e2e-test-config` (type `project`): tracker, repos or team per layer, assignees, labels, screenshot location, the skill's label, the date of the last run and the last retest. Later runs read it and ask nothing.

The skill's label is `e2e-test` unless the project already uses that name for something else. Create it when missing (`gh label create e2e-test --description "Found by end-to-end testing"`). Retest finds issues by this label, so every issue gets it.

## Before creating anything

- Search the tracker for an existing issue (open, and closed in the last 90 days) on the same endpoint or screen. A match that is open: don't file; list it in the report as "already tracked" with what is new. A match that is closed: file a new issue that links it.
- One OK from the user covers the whole list. Anything added after the OK needs a new one.

## GitHub

Screenshots go to one dedicated branch, `review-assets`, never to a working branch, and nothing else is ever pushed.

```bash
git -C "$REPO" fetch origin review-assets 2>/dev/null
git -C "$REPO" worktree add "$RUN/assets" review-assets 2>/dev/null || git -C "$REPO" worktree add --orphan -b review-assets "$RUN/assets"
mkdir -p "$RUN/assets/e2e-review-$DATE"
cp -r "$RUN"/testers/*/screenshots "$RUN/assets/e2e-review-$DATE/"
git -C "$RUN/assets" add "e2e-review-$DATE"
git -C "$RUN/assets" commit -m "Add e2e review screenshots $DATE"
git -C "$RUN/assets" push origin review-assets
git -C "$REPO" worktree remove "$RUN/assets"
```

Copy each tester's screenshots into `e2e-review-<date>/<tester>/`, only the files an issue references plus the passing-state set. Look at every image before the push: no token, password, real customer data or private email visible. Link images in the issue by commit SHA so later pushes don't break them:

```
![students list at 390px, ar](https://github.com/<owner>/<repo>/blob/<sha>/e2e-review-<date>/<tester>/<file>.png?raw=true)
```

Create issues from the drafted files, one command each:

```bash
gh issue create --repo <owner>/<repo> --title "<title>" --body-file "$RUN/issues/<n>.md" --label e2e-test --label <labels> --assignee <login>
```

Private repo images render only for people with access; that is expected.

## Linear

Use the Linear connector for the workspace the project belongs to. Upload screenshots with its file upload (`prepare_file_upload`) and put the returned markdown in the Evidence section. Create with `save_issue`: team, project, the `e2e-test` label, assignee, priority from severity (Critical 1, High 2, Medium 3, Low 4). Keep `Where to look` and long request dumps in a collapsible "Agent notes" block at the end.

## Jira

Use the Atlassian connector when it is authenticated; otherwise write the issue files and tell the user they are ready at the run folder's absolute path. Attach screenshots to the issue; label `e2e-test`; priority from severity.

## Error-tracker link

Put the tracker issue's permalink in Evidence. When the connector supports linking an external issue, link it. Never resolve, ignore, assign or comment on the tracker issue.

## Wording

- Title in plain words: what is wrong, where ("Cancelling a paid booking leaves the invoice as paid"), not the error class.
- No real password or token anywhere: "seeded password", `Bearer <admin token>`.
- No mention of AI tools or of how the issue was found beyond "end-to-end test run on <date>". No Co-Authored-By lines.
- Group small same-kind findings on one screen or endpoint into one issue with a checklist; never group across layers, kinds or severities.
- Security findings get the `security` label, UX findings `ux`, accessibility findings `accessibility` and performance findings `performance`. Never file a Critical or High security finding as a public issue: when the repo or tracker is public, show the user the draft and ask where it goes (a private security advisory, a private tracker, or a direct message), and file nothing for it until they answer.
