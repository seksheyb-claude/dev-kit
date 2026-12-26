---
name: finishing-a-development-branch
description: Use when implementation is complete, all tests pass, and you need to decide what happens to the branch next - whether to merge it, open a pull request, keep it as-is, or discard the work
---

# Finishing a Development Branch

Ask the user what happens to a finished branch, then do it without losing work. Opening a pull request
belongs to the `ship` skill; this skill owns the local merge, the discard and the worktree cleanup.

## 1. Check the state

Run the project's tests. If they fail, show the failures and stop.

```bash
GIT_DIR=$(cd "$(git rev-parse --git-dir)" && pwd -P)
GIT_COMMON=$(cd "$(git rev-parse --git-common-dir)" && pwd -P)
WORKTREE_PATH=$(git rev-parse --show-toplevel)
```

`GIT_DIR` equal to `GIT_COMMON` means a normal checkout; different means a worktree. Find the base branch
from the open PR, else the remote's default branch, else ask.

## 2. Ask

If the caller already named the answer, take it and skip the question. On `milestone/<M>` or
`milestone/<M>-close` the answer is always **keep**: the DevKit pipeline ships those branches itself.

```
Implementation complete. What would you like to do?

1. Merge back to <base-branch> locally
2. Push and open a pull request
3. Keep the branch as it is
4. Discard this work
```

On a detached HEAD, leave out option 1; option 2 needs a branch name first.

## 3. Do it

**Merge locally.** Work from the main checkout, because a worktree cannot be removed from inside itself:

```bash
cd "$(git -C "$GIT_COMMON/.." rev-parse --show-toplevel)"
git checkout <base-branch> && git pull && git merge <feature-branch>
```

Run the tests on the merged result. Only if they pass, clean up the worktree, then
`git branch -d <feature-branch>`. In that order: git refuses to delete a branch a worktree still uses.

**Pull request.** Use the `ship` skill. It is done when you have the PR's URL, not when the branch is
pushed. Keep the worktree for review feedback.

**Keep.** Report the branch name, and the worktree path if there is one. Change nothing.

**Discard.** Show the branch, its commits and the worktree path, and have the user type `discard`. Then,
from the main checkout, clean up the worktree and run `git branch -D <feature-branch>`.

## 4. Worktree cleanup

Only after a local merge or a discard, and only for a worktree under `.worktrees/` or `worktrees/`, which
DevKit created:

```bash
git worktree remove "$WORKTREE_PATH" && git worktree prune
```

Leave any other worktree in place, because the tool that created it still tracks it. If the environment
has a tool for leaving a worktree, use that.

Never force-push here.
