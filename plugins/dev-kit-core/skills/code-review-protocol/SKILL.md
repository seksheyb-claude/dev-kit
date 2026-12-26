---
name: code-review-protocol
description: Use when running a phase's review rounds, requesting a code review, or acting on review feedback. Covers the round roster, triage into one fix set, the re-check and stop rules, and how to check a review before acting on it.
---

# Code Review Protocol

Reviewers only read; one fix pass writes; a re-check looks at the fixes. Part 1 runs a phase's
review. Part 2 covers a single ad-hoc review. Part 3 applies to feedback from either.

## Part 1: Phase review

At most **3 rounds**, counting the first review as round 1.

### Risk

Read `**Risk:**` in the phase's `ROADMAP.md` entry: `small`, `normal` or `high`. If it is missing,
judge it and say so in one line. If the diff touches a path in `sensitivePaths.critical`
(`complexity.config.json`: the project's `.claude/bin/` copy, else the `dk` plugin's), the risk is `high`
whatever the line says. Never lower it. If fixes raise the risk in a later round, add
`security-auditor` to that round with `scope: "full"`.

### 1. Freeze

Commit the work and pin that commit. Every reviewer in the round reads the same one; otherwise one
defect at two line numbers looks like two, and a fixed one looks open.

`diffBase` is the previous phase's last `reviewed_sha`, or the milestone's base (its merge base with the
default branch) for the first phase. Fixes made after the previous phase's last review are then part of
this one.

### 2. Review

| Reviewer | Round 1 |
|---|---|
| `code-review-gate`, round mode | always |
| `qa` | when the phase shipped UI |
| `design-reviewer` | when the phase shipped UI and risk is `normal` or `high`. The milestone design review covers the pages of a `small` phase |
| `security-auditor` | when risk is `high` |

`qa` and `design-reviewer` run with `report_only`. Their full modes fix and commit, which would change
the tree under the other reviewers. Settle the test framework before round 1. After each round, check
that HEAD is still the frozen commit and no source file changed; if not, a reviewer wrote to the tree:
undo it with the operator's consent and run the round again.

Model and effort: agent defaults, adjusted for this phase's risk per ${CLAUDE_PLUGIN_ROOT}/references/model-routing.md.

Run the
workflow for every round, even with one reviewer, because it computes the verdict:

```
Workflow({
  scriptPath: "<dev-kit-core>/references/workflows/review-finders.workflow.mjs",  // root: run `dev-kit-core-root`
  args: {
    frozenSha: "<commit>", phaseDir: "PHASE/", round: 1,
    risk: "normal", shippedUi: false,
    roster: [
      { lens: "code-review-gate", inputs: { branch: "<branch>", diffBase: "<full sha>", priorRoundsGlob: "PHASE/reviews/round-*/findings.json" } }
      // { lens: "qa", inputs: { appUrl } }, { lens: "design-reviewer", inputs: { uiSpecPath } },
      // { lens: "security-auditor", inputs: { threatModelPath: ["PHASE/<NN>-*-PLAN.md", ...] } }   // every plan of the phase
    ]
  }
})
```

Lens names stay bare. `notRun` gives the error of a reviewer that did not start. Resume a run that died with
`Workflow({ scriptPath, resumeFromRunId })`.

### 3. Triage

Do this yourself, without agents, before anything is fixed:

- **Merge by defect, not by report line.** Match on file, lines and claim; keep the highest severity
  and note who raised it. Unmerged, one defect becomes several tracks editing the same file.
- **Classify each failing test** as a code bug, a bad test or a stale fixture. Only the first is a
  defect in the code. A fixer handed an unclassified failure tends to weaken the assertion.
- **Send missing features back to the build**, with a plan. A bug-fixer should not design a feature.
- **Drop findings dismissed earlier.** Query the vault once for the merged set (type 6, this phase
  and `project`, per `${CLAUDE_PLUGIN_ROOT}/references/vault-recall.md`). A dismissal covers one claim about unchanged
  code; if that code moved, judge the finding again. Record each finding you drop and why, and save
  new dismissals with `vault-save`.
- **Keep P3, P4 and pre-existing problems out of the fix set.** List them for the operator, with any
  serious pre-existing problem first.

Write the merged P0–P2 set into `PHASE/reviews/round-<n>/findings.json`, creating it if
`code-review-gate` did not run. Put every entry in `blockers` with its `class`, `severity`,
`lead_file` and `files`, because the fix pass reads only `blockers`, and make `counts` match. The ship
step adds up what the records cover, so each needs `reviewed_sha` (the frozen commit), `diff_base` (the
workflow's `diffBase`) and `complete`. In a file you create, `complete` is `true` only if every reviewer
in the round finished. Copy the workflow's `humanChecks` into `human_checks`, one entry per check when two reviewers name the same, each with `test`, `expected` and
`why_human`. They need a real device, a real network or a person: do not ask for them here and do not count them
as unfinished. Verification asks for each once. Commit the record.

### 4. Act on `nextStep`

| `nextStep` | When | Do |
|---|---|---|
| `done` | nothing above P3 | Leave the loop. |
| `fix_then_done` | P2 is the worst | Run the fix pass, confirm the tests pass, leave the loop. P2 does not start a round. |
| `fix_and_recheck` | P0 or P1 open, or P2 beside an unfinished check | Run the fix pass, then open the next round. |
| `rerun` | a reviewer returned nothing or left a check unfinished | Remove the cause (start the app, supply the file), then open the next round. |
| `ask_operator` | round 3 ended with a P0 or P1, a missing reviewer or an unfinished check | Stop. Show what is open and ask. Do not open round 4. |

The workflow counts raw reports. If triage removed findings, read the table again with the triaged
counts. A missing reviewer or an unfinished check is never clean, and triage cannot remove it. If you
cannot remove its cause, ask the operator now rather than spending the next round on it.

**Fix pass:** one `bugfix-wave` run over the merged set, with the phase branch as source and that
`findings.json` as input. Run it once for all reviewers, since only the merged set shows which
findings share a file. It must finish merging before you freeze again.

**Next round:** freeze the new commit and run the workflow with
- `round` increased by one, and `previousSha` set to the last round's commit;
- `activeLenses` from the last result as the roster. Each re-checks its open findings and unfinished checks, the
  fixes, and the code they touch. It does not repeat its full pass;
- `scope: "full"` only for a lens in `fullReviewLenses`, which has no usable review yet.

A reviewer that came back clean is not sent out again, except `code-review-gate`, which reads every fix. Still, no extra round confirms a clean result.

## Part 2: A single review

For work outside a phase, use `/dev-kit-core:review`, or fill in [code-reviewer.md](code-reviewer.md)
for a `general-purpose` subagent. Give it the commits and the requirements, not your conversation.
It does not replace round 1 of a phase review.

## Part 3: Acting on feedback

**Check the review first.** It is the reviewer's own account.
- Compare it with `git diff --name-only <base>..<head>`. If it cites none of those files, run it
  again. Files it never mentions are unreviewed, not clean.
- Open one cited `file:line`. If it does not say what the review claims, do not rely on the review.
- "Ready to merge" is an opinion. Run the tests and type check yourself, or say there are none.

**Then check each finding against the code.** Look for the reason the code is as it is, and whether
the fix breaks something else. Push back with evidence when a finding is wrong, adds something nothing
uses, or conflicts with a decision the operator made; take that last case to the operator. If items
are unclear, ask before implementing any related ones. Say so when you cannot verify a finding.

Fix blocking problems first and test each fix. Report what changed, without praise or thanks. Answer
inline GitHub comments in their own thread
(`gh api repos/{owner}/{repo}/pulls/{pr}/comments/{id}/replies`).
