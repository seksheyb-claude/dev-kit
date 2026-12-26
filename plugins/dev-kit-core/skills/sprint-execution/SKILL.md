---
name: sprint-execution
description: Use when executing a written plan with multiple tasks or parallel tracks, or one large mechanical change across many files. Covers wave-based dispatch of builders in isolated git worktrees, briefs and handovers, orchestrator merges with a test run after each, a progress ledger, and recovery after a dead run. Trigger when asked to "execute the plan", "run the sprint", "dispatch the waves", "migrate every X to Y", or when a plan file with a parallel execution map exists.
---

# Sprint Execution

Run a written plan in waves. Each track gets one builder, one worktree and one branch. You are the
orchestrator: you merge, run the tests after merging, and keep the ledger. A sequential plan is a sprint
with one track per wave. A few independent tasks with no plan need no sprint: start one agent per task.

The build has no review or verification agents. Builders test their own work and you test the merged
result; review is step 10 and verification is step 11.

| Path (`PHASE/` = `docs/milestones/<M>/phases/<NN>-<slug>/`) | Holds |
|---|---|
| `PHASE/<NN>-<MM>-PLAN.md`, `PHASE/<NN>-<MM>-SUMMARY.md` | A plan, and its builder's record |
| `docs/state/sprint/progress.md` | The ledger you recover from |
| `docs/state/sprint/<plan-id>-brief.md`, `<plan-id>-report.md` | Handoffs to and from a builder |
| `docs/milestones/<M>/ROADMAP.md` | Plan checkboxes; only you tick these |

A path given in the plan or in `CLAUDE.md` wins.

## 1. Before the first wave

- Read the plan set and the ledger. Never re-dispatch a task that the ledger marks complete
  under the same milestone and plan ID; task and phase numbers repeat.
- Look for tasks that contradict each other or the constraints. Ask about those together with every
  `Ask first` item and `checkpoint:decision` you can settle now, in one message. If there are none,
  start.
- Work on the sprint's integration branch. In a DevKit milestone that is `milestone/<M>`, checked out in the
  main working tree, with no worktree of your own. Otherwise do not build on the default branch unless the
  user agreed to that. If they want isolation and you are not already in a worktree, use the
  `EnterWorktree` tool, or `git worktree add .worktrees/<name> -b <branch> <base>` with `.worktrees/`
  ignored by git. The tool may start from the remote's default branch, so check `git log -1`. Then
  install dependencies and run the tests once, so that you know which failures were there before.
- Orchestrator effort is the level in the map header. `high` is the most you may choose; `xhigh` and
  `max` need the operator to name them.

For a rebuild from `VERIFICATION.md` gaps with no new plan, each gap is a task. Group gaps that share
files into one track, and declare signals for each track.

Between waves, keep going without check-ins. Stop for a blocker you cannot clear, a decision that
belongs to the operator, or a fault in the plan.

## 2. Branch rules

- Each track cuts `sprint/w<N>-<track-name>` from the integration branch.
- Builders commit and return. They do not merge, rebase or delete branches: a rebase would pull another
  track's unfinished work into their tests.
- You merge. Git allows one checkout per branch, so a builder could not merge into yours anyway.
- One wave per run. The next wave starts only when the integration branch holds all of this one, because
  that is what its worktrees are cut from.

`bugfix-wave` uses different branch rules on purpose. Do not mix the two.

## 3. Dispatch a wave

First commit the briefs to the integration branch; a worktree sees only what is committed. Record that
branch's HEAD sha and the wave number in the ledger as the base commit.

**Base sync.** Every builder's first action is `git checkout -b <track-branch> <integration-branch>`, then
checking that its brief is there. A worktree's base is fixed when the session starts, so without the start
point it misses the plan and earlier merges. Do not use `git reset --hard` for this; auto mode refuses it.

**Model and effort** come from the map's columns, which the plan gate has checked. Pass `inherit`
to the script as it is; on an inline call, leave `model` out. For a row without values, judge its signals
with `${CLAUDE_PLUGIN_ROOT}/references/complexity-signals.md` and pass the result.

**Two or more tracks: use the workflow script.** A plan with a map is the request for it.

```
Workflow({
  // run `dev-kit-core-root` and put its output in place of <dev-kit-core>
  scriptPath: "<dev-kit-core>/references/workflows/sprint-execution.workflow.mjs",
  args: {
    integrationBranch: "milestone/<M>",
    planPath: "PHASE/<NN>-01-PLAN.md",     // the plan that holds the map
    wave: 1,
    tracks: [{
      name: "track-api",
      branch: "sprint/w1-track-api",
      briefPath: "docs/state/sprint/04-01-brief.md",
      reportPath: "docs/state/sprint/04-01-report.md",
      model: "sonnet", effort: "medium",
      skillId: "..."                       // optional lane skill; the builder loads it
    }]
  }
})
```

The script header lists the optional args. The script only dispatches: it cannot merge, write the ledger or
ask a question. It takes one wave and throws on `waves`. Put the `runId` in the ledger.

Creating several worktrees at once may fail on `.git/config.lock`. If a wave fails that way, run it
again with `stagger: true`, which finishes the first track before it starts the rest. If that fails too,
dispatch by hand as below and report it.

**One track, or a re-dispatch: use an inline `Agent` call** with `isolation: "worktree"` and
`run_in_background: true`. If you make several, send each in its own message because of the same lock.
Put the base sync and the builder rules in the prompt; the script adds them by itself.

## 4. Briefs and builder rules

Pass files, not pasted text: whatever you paste stays in your context. A brief holds the track's
`<task>` blocks in full, the plan's constraints, interfaces from earlier waves, your answers to open
questions, and the SUMMARY path. Builders do not need the whole plan or the history.

Rules for every builder:

- Meet each task's goal within its scope. Choose your own steps unless the task gives them.
- Run each task's `<verify>` and the project's tests, and report the exact command and its result. For
  a `tdd="true"` task, write the failing test first.
- Commit each task on the track branch.
- Before returning, commit the report and the SUMMARY (`${CLAUDE_PLUGIN_ROOT}/references/summary-template.md`). The worktree
  is deleted on return, and anything not committed goes with it.
- Leave the roadmap, ledger, metrics and `docs/state/STATE.md` alone.
- At an `Ask first` item or checkpoint, commit what is done and return `NEEDS_CONTEXT` with the question.

## 5. Handover

```
Track: <name>
Branch: <branch>
Merged: no
Tasks completed: T1, T2, ...
Commits: <sha ...>
SUMMARY.md: committed
Tests: <command> → <result>
Conflicts handed off: <file> — <description> | none
Notes for orchestrator: <anything outside this track> | none
Status: DONE | DONE_WITH_CONCERNS | NEEDS_CONTEXT | BLOCKED
```

The script returns the same fields as JSON, plus `branches`, `tracksNeedingRedispatch`,
`tracksNeedingAction` and `conflicts`.

- **DONE_WITH_CONCERNS**: settle a concern about correctness or scope before you merge. Put the others in
  the ledger.
- **NEEDS_CONTEXT**: get the answer, then re-dispatch.
- **BLOCKED**: change something before you retry: more context, a stronger model, a smaller task. If the
  plan is wrong, take it to the user.
- **No handover**: the track is not done, even if the rest of the wave is. Re-dispatch it before you call
  the wave complete.

To re-dispatch, look at the branch first. If it has commits worth keeping, remove its old worktree and
have the builder check that branch out in place of the base sync. If not, delete the branch and start
over.

## 6. After the wave

Work on the integration branch, in the tree that has it checked out.

1. **Merge** each branch in `branches`, skipping any already merged. Resolve conflicts yourself; you hold
   the plan. If two tracks made opposite design choices, the plan is at fault, so ask the user.
2. **Verify the handover against git.** It is the builder's own account, not proof.
   - `Merged:` `git log <integration-branch>..<branch> --oneline` is empty for every branch. Anything
     listed is unmerged work: stop and merge it.
   - `Tests:` re-run the project's test command yourself after each merge. Two branches that pass alone
     can fail together. If it fails, find the cause and fix it, or dispatch a fix, before the next
     merge. When the project has no test command, run the check the plan names, or the project's lint,
     schema or guard scripts, and record what you ran. An absent check is recorded as absent,
     never as passed.
   - `Status:` `git log <base-commit>..<branch> --oneline` covers every task in the brief, and SUMMARY.md
     and the report are committed. If not, the track is not done, whatever it says.
3. **Clean up** only after step 2 passes: remove the wave's worktrees (`git worktree unlock` first if
   needed) and delete the merged branches.
4. **Record** progress in the roadmap, metrics if the project has a command for them, and one ledger line
   per task (for a large mechanical change, the unit's track name in place of `Task N`):
   `<M> <plan-id> Task N: complete (commits <base7>..<head7>, tests <command>: <result>, concerns: <one line or none>)`.
   List open concerns in your final report so the review can look at them. Commit these files together with the next
   wave's briefs, or alone after the last wave.
5. Start the next wave as a new run.

**After a dead run or a compaction**, trust the ledger, `git worktree list` and `git branch` over memory.
Repeating finished work has been the most expensive failure here. A dead run leaves its worktrees and
branches behind. Resume with `resumeFromRunId`, which replays finished tracks, unless you have already
merged or deleted that run's branches; then dispatch only what is missing.

**After the last wave**, use `finishing-a-development-branch`; the user decides what happens to the
branch. Outside the pipeline, say that nothing has been reviewed yet and offer `/dev-kit-core:review`.

## 7. Large mechanical changes

Use this when one rule applies in many places and each place can change alone: renaming an API, replacing
a library call, moving tests to a new runner. If the places need different design decisions, write a
normal plan.

1. **Research.** Find every place, and list those that do not fit the rule. Try the change on one or two,
   and write down the exact recipe and the command that proves a unit works.
2. **Split** into 5 to 30 units. Units share no files, and the project still builds after any one of them
   merges. If they need something shared first, such as an adapter, that is wave 1. For fewer than 5, use
   a normal plan. For more than 30, make units larger or run in rounds.
3. **Get one approval** of the recipe, the units, the proof command and what you leave out. After that,
   ask only if the recipe turns out to be wrong.
4. **Dispatch** as in section 3, one track per unit, with `batch: true`. Each unit is one worktree, one
   change and one test run. The brief is the recipe plus that unit's files. Extra units wait in a queue.
5. **Finish** as in section 6. A failed unit does not hold up the others: fix it or list it. If several
   fail for the same reason, stop and correct the recipe. At the end, search for the old pattern and
   account for every place still there.

The plan is one file: the recipe once, then one map row per unit, all with the same plan ID. Builders
write no SUMMARY, since they would all write the same file; you write one after the last merge.
