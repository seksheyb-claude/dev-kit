---
name: bugfix-wave
description: Fixes a list of bugs in parallel. Groups findings into tracks that share no files, runs the tracks in waves, one agent and git worktree each, merges them into the source branch, and cleans up. Use when given a bug list, review findings or a findings.json, or asked to "fix these", "execute these findings", "run the fix wave" or "parallel fix".
---

# Bugfix wave

Turn a list of findings into merged fixes. You classify the findings, split them into tracks, write the
prompts and reconcile at the end. The workflow script runs the waves, and each track merges itself, so a
whole round can run unattended.

Being given a bug list is the request to run; do not ask for confirmation. Nothing is pushed to a remote.
For a few independent tasks that are not bugs, start one agent per task instead. `sprint-execution`, where
the orchestrator merges, uses different branch rules on purpose; do not mix them.

## 1. Read the input

**Source branch:** the one the caller names, else the current branch. Do not assume `main`. Tracks are cut
from it and merge back into it.

**Mode 1, a list in the conversation.** Give each finding an ID (keep the caller's), a priority P0, P1 or
P2, a one-line summary, the files a fix will touch, and the findings it depends on.

**Mode 2, a `findings.json`.** Use the path you were given. Without one, use
`docs/milestones/<M>/phases/<NN>-<slug>/reviews/round-<n>/findings.json` for the active phase and its latest
round. Read only `blockers`. Each entry is a defect class with one or more instances: `class` (copy it
verbatim), `severity`, `lead_file` and `files`. This mode ends with a `fixes.json` (section 6).

## 2. Plan tracks and waves

- **Track:** findings in one area of the code, usually 2 to 6. Two findings that touch the same file go in
  the same track, or in different waves. Findings that depend on each other in a circle go in one track.
- **Wave:** tracks that can run at the same time. A track goes in a later wave when it needs an earlier fix
  or shares a file with an earlier track. More than three waves usually means a dependency is not real.
- **Model and effort:** use what the input declares. Otherwise judge each finding with
  `${CLAUDE_PLUGIN_ROOT}/references/complexity-signals.md`; a security or data-loss fix gets `high` effort. A
  track takes the highest values among its findings.
- **Branch:** `bugfix/w<wave>-track-<area>`.

## 3. Preflight

A session that died earlier leaves worktrees and branches behind. Look before you dispatch:

```bash
git worktree prune && git worktree list
git branch --list 'bugfix/w*-track-*' 'worktree-agent-*'
```

- **A worktree under `.claude/worktrees/` that no live run owns:** if it holds the source branch or one of
  your branch names, it blocks this run. Remove it with `git worktree unlock <path>` and
  `git worktree remove --force <path>`. That discards its uncommitted work, so if you cannot tell whether it
  is dead, ask.
- **A branch with a name you are about to use:** `git checkout -b` fails on it. A leftover branch is not
  automatically safe to delete. Run `git log <source-branch>..<branch> --oneline`. Empty means it is merged,
  so delete it. Anything listed is unmerged work: keep it, show it to the user, and use another name. Do not
  rely on `git branch -d` to judge this, because it compares with `HEAD`, not with the source branch.

Then free the source branch: run `git checkout --detach` in your working tree. Git refuses a push into a
branch that any working tree has checked out. If `git worktree list` shows another tree holding it that is
not yours to change, run anyway: every track will return unmerged, and you merge them all in section 5.

Tell the user in a few lines what the preflight found, and the waves, tracks, findings, models and efforts.

## 4. Dispatch

With 2 or more tracks, make one call for all waves. The script header holds the full contract.

```js
Workflow({
  // run `dev-kit-core-root` and put its output in place of <dev-kit-core>
  scriptPath: "<dev-kit-core>/references/workflows/bugfix-wave.workflow.mjs",
  args: {
    sourceBranch: "<source-branch>",
    rules: "<the track rules below, verbatim>",
    waves: [{ wave: 1, tracks: [
      { name: "track-schema", branch: "bugfix/w1-track-schema", model: "opus", effort: "high", prompt: "..." }
    ]}]
  }
})
```

With exactly 1 track, use an `Agent` call with `isolation: "worktree"`, and put the track name, both branch
names, the rules and the track prompt in it yourself.

Creating many worktrees at once can fail on a git lock file. Dispatch the tracks that failed that way again
as a smaller wave.

**Each track's `prompt`** is all the agent knows besides the rules, so give it:

- each finding or class with priority, `file:line`, how it fails, and what a correct fix looks like. "Change
  `published_at` to `publishedAt` in the query at line 14" is usable; "fix the resolver" is not;
- a file to copy the pattern from, when there is one;
- the files it may touch, including the area to search for more instances, and the files other tracks own;
- whether class-wide fixes are required or only recommended.

### Track rules

```
START. Run `git checkout -b <your branch> <source branch>` first. Your worktree's base was fixed when the
session started, so without this you miss the fixes of earlier waves.

FIX.
- Read the code around each location first. A finding is guidance, not a patch. If the code no longer
  matches it, or it is not a bug, change nothing and report it.
- Class-wide fix, required for P0 and P1 from a findings.json and recommended elsewhere: name the defect
  class, search your area for every instance, and fix them all. The lead file is only the starting point.
- Add a regression guard for each class: a test that fails without the fix, a lint rule, a type constraint
  or a CI check. Documentation is not a guard. A P2 needs one only where it is cheap.
- If a class cannot be fixed everywhere, for example because it needs a breaking change, report it as
  unresolved with the reason.
- Run the type check and the tests that cover the change. Only new failures count. Missing dependencies in a
  worktree are normal: install them, or say what you could not run.
- One commit per finding or class: `fix: <id> <short description>`, with the files in the body. A class fix
  ends with `structural fix — applied to N call sites`. Commits survive if you are cut off.
- If a fix fails its checks and you cannot repair it, restore the files you touched with
  `git checkout -- <file>` and report it. Leave nothing uncommitted.
- Touch only your own files.

MERGE, after your last commit. Other tracks merge at the same time.
1. Run `git push . HEAD:<source branch>`. If it succeeds, you are merged.
2. Rejected as non-fast-forward: run `git fetch . <source branch>` and `git merge --no-edit FETCH_HEAD`, run
   your checks again, and go back to 1. Try at most 5 times.
3. A conflict in a file you do not own: `git merge --abort`, stay unmerged and report the file.
4. Rejected with "branch is currently checked out": stop, stay unmerged and quote the message. This is
   normal, and the orchestrator will merge you.
`git push .`, `git fetch .` and `git merge` are the only merge routes. Never use `git update-ref`,
`git symbolic-ref` or edit `.git/refs`. They succeed, because they skip the checked-out-branch check, and
that is the danger: the tree that holds the branch is left staged to undo your commit, and the next commit
there reverts it without a conflict.
Do not delete your branch.

RETURN these fields:
- track, branch, merged (true or false), merge_note (the exact rejection or reason, when not merged)
- classes_fixed: class (verbatim, or finding ID and summary), instances_touched, files, regression_guard
  (file, test or rule name, one line)
- unresolved: class, rationale
- not_cleanly_fixed: id, outcome, detail. Outcome is one of: non-issue | requires human verification |
  rolled back: fix caused errors | skipped: code context differs from finding.
  Use "requires human verification" for a logic fix that is committed but that no test proves.
- conflicts_handed_off: file, description
```

## 5. Reconcile and clean up

Do this once, after the run, also when the workflow failed. The script cannot use git, so nothing else will.
Some unmerged tracks are normal.

1. **Reattach.** Run `git checkout <source-branch>`, because a merge on a detached HEAD does not reach the
   branch. If another tree holds the branch, merge in that tree with `git -C <path> merge <branch>`.
2. **Read `git status --porcelain`** in the tree that holds the source branch, before you commit or merge and before believing any `merged: true` that
   followed a rejection.
   - Letter first (`A `, `D `, `M `): a track moved the ref with plumbing, and the index is staged to undo its
     commit. Run `git restore --staged --worktree <files>`, and remove any file that the commit had deleted.
     `git checkout -- <files>` does not repair the index. Committing here would lose the fix.
   - Space first (` M`): leftovers from another worktree. Look at them, then `git checkout -- <files>`.
3. **Merge what is missing.** For every entry in `branches`, `git log <source-branch>..<branch> --oneline`
   must end up empty; a track's own `merged` value is not proof. Resolve conflicts yourself. If two tracks made
   opposite choices, ask the user.
4. **Handle `dropped`.** A track without a handover is not done. Merge the commits it made, and re-dispatch or
   report the rest as unfixed.
5. **Check for a stale base.** A later wave was cut without the fixes of any track that had not merged. Look
   again at later tracks that share files with it, or at all of them if the whole wave failed to merge. A
   merge can then be wrong without a conflict, so re-dispatch if in doubt.
6. **Run the project's tests** on the source branch. Fix what the merges broke.
7. **Clean up:** remove each track's worktree, then its branch and its `worktree-agent-*` branch. Use
   `git branch -d`; use `-D` only for a branch that passed step 3.

### When a track could not merge

"Branch is currently checked out" is an expected, benign outcome with several causes. The source branch's
line in `git worktree list` shows which one:

| Held by | Cause | Do |
|---|---|---|
| Your own tree | You did not detach, or reattached while a track was still pushing | Merge as in step 3 |
| The primary worktree, not yours | A person or a parent orchestrator has it | Merge there, or report the branches |
| An old `.claude/worktrees/agent-*` | Left by a dead run | Remove it as in section 3, then merge |
| Nothing | It was released since | Merge as in step 3 |

If a whole wave lost the race on non-fast-forward, split it before you run it again. To continue a run that
died, use `resumeFromRunId`, unless you have already merged or deleted its branches; then dispatch only what
is missing.

## 6. Report

Mode 1: a few lines on what was fixed, conflicts you resolved, and every `unresolved` and
`not_cleanly_fixed` item.

Mode 2: write `fixes.json` beside the input file, or where the caller says, and reply with its path and
contents only.

| Field | Value |
|---|---|
| `round` | the round number, or `null` |
| `source_branch` | the source branch |
| `classes_fixed` | one entry per class: `class`, `instances_touched` (summed over tracks), `files` (union), `regression_guard` |
| `unresolved` | `class` and `rationale` |
| `not_cleanly_fixed` | every entry any track reported, with `id`, `outcome` and `detail`. It is separate from `unresolved`, and an entry here must not be counted as fixed |
| `next_action` | `re-run round <K+1> verification`, or `escalate <count> unresolved classes` |

A class counts as fixed only with at least one instance, its files, and, for P0 and P1, a regression guard
that a machine checks. If one is missing, have it added or move the class to `unresolved`.
