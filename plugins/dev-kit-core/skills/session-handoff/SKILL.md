---
name: session-handoff
description: Save unfinished work outside the /dk pipeline so that a new session, branch or worktree can continue it, or load a saved handoff. Use when asked to save progress, checkpoint or hand off a session, or to resume, restore context or pick up where you left off.
---

# Session handoff

Inside a `/dk:run` pipeline you do not need this: `.dk-state`, `docs/state/STATE.md` and the journal hold the
position, and `/dk:run` resumes from them. To reopen the same conversation on the same machine,
`claude --resume` is enough. This skill is for other work that must continue in a session that has not seen it.

Handoffs live outside the repo, so they survive a branch or worktree change:

```bash
SLUG=$(git remote get-url origin 2>/dev/null | sed -E 's|/*$||; s|\.git$||; s|.*[:/]([^/]+/[^/]+)$|\1|' | tr '/' '-' | tr -cd 'a-zA-Z0-9._-')
ROOT=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null || echo "$PWD/.git")")
DIR="$HOME/.claude/context/${SLUG:-$(basename "$ROOT" | tr -cd 'a-zA-Z0-9._-')}"
find "$DIR" -maxdepth 1 -name '*.md' 2>/dev/null | sort -r | head -20    # newest first
```

A cloud container loses that folder when it is replaced. There, commit and push the work as well, and put the
handoff text in your reply.

## Save

Write a new file, `$DIR/<YYYYMMDD-HHMMSS>-<short-title>.md`, and never overwrite an old one. Take the content
from git and the conversation, without asking.

```markdown
---
status: in-progress
branch: <branch>
timestamp: <ISO 8601>
files_modified: [<uncommitted files, from git status>]
---

## Working on: <title>

### Summary
<the goal, and how far it is>

### Decisions Made
<each choice and why>

### Remaining Work
<next steps in order>

### Notes
<blockers, open questions, and what was tried and failed>
```

Leave out secrets. A decision or lesson that matters beyond this piece of work also goes in the vault, with
`vault-save`. Report the file's path.

## Resume

Take the file that matches the title the user gave, else the newest by file name, from any branch. Compare it
with `git status` and `git log`, since the repo may have moved on. If its branch is not the current one, say
so. Then summarise the goal and the first remaining step, and wait for a go-ahead before you change code.
