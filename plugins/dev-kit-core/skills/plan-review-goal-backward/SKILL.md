---
name: plan-review-goal-backward
description: Checks whether a phase plan will really reach its goal, working back from the outcome — outcomes no task delivers, missing wiring, dropped or watered-down decisions, tasks a builder cannot act on. Use when asked "will this plan achieve its goal?", directly or through the plan-reviewer agent with lens=goal-backward.
---

# Plan review: goal-backward

Start from what must be true when the phase is done, and check that the plan makes each of those things
true. A plan can have every task filled in and still miss: "create the auth endpoint" is there, but
nothing hashes the password. Assume the plan has such a hole and look for it.

Read what the tasks do, not what they are called. Rate what you find by its effect. Do not soften a
blocker into a warning because the rest of the plan is good. This is a review of the plan text and the
code it builds on; do not run the application.

`PHASE` = `docs/milestones/<M>/phases/<NN>-<slug>/`. Read the plans in it, `<NN>-<MM>-PLAN.md`, with the
phase's entry in `docs/milestones/<M>/ROADMAP.md`, the spec, `CLAUDE.md`, and `PHASE/CONTEXT.md`,
`DISCOVERY.md`, `RESEARCH.md` and `PATTERNS.md` where they exist.

Requirement IDs without a task belong to `analyze`; waves, dependencies between plans and file ownership
belong to `gate-plan-review`. Both run in the plan gate.

## Checks

**1. Outcomes.** List what must be true for the goal, from the user's side: "a user can log in and stay
logged in", not "the JWT library is added". Find the tasks that make each one true.
- BLOCKER: no task delivers it, or the tasks deliver only part of it.
- MAJOR: the plan's own `must_haves` are missing, or name implementation details instead of outcomes.

**2. Wiring.** Parts must be connected, not only created: component to API, API to database, form to
handler, state to screen. Some task has to say that it makes the connection.
- BLOCKER on a path the goal needs. MAJOR on a secondary path.

**3. Tasks.** A builder can act on each task and tell when it is done: files, goal, scope with what not to
touch, evidence, a check that can be run, and a measurable done condition. Ask for exact steps only where
the order matters or the action is hard to undo.
- BLOCKER: one of those is missing, or a task needs something that a later task makes.
- MAJOR: a track holds unrelated goals, mixes a risky change (auth, payments, data migration) with routine
  work, or has nothing to check until its end.

**4. Decisions** (`## Decisions` in `CONTEXT.md`, D-XX; format: `${CLAUDE_PLUGIN_ROOT}/references/context-template.md`). Read the full decision, then what the task
delivers. Citing the ID proves nothing.
- BLOCKER: no task implements a locked decision, a task contradicts one, or a task builds a deferred idea.
- BLOCKER, never less: a task delivers a reduced version. Signs are "v1", "static for now", "hardcoded",
  "placeholder", "basic version", "wired later", "stub" and "too complex". The fix is to deliver it in full
  or to recommend a phase split, with the grouping.
- What `CONTEXT.md` leaves to Claude's discretion is not a finding.

**5. Tiers** (the Architectural Responsibility Map in `RESEARCH.md`).
- BLOCKER: a security-sensitive job (auth, access control, input validation) sits in a less trusted tier,
  such as token checks in the browser. MAJOR: any other mismatch.

**6. Feedback during the build.** Skip it if the project does not use automated checks.
- BLOCKER: a check that never exits, such as watch mode; three implementation tasks in a row without an
  automated check; or a task that relies on a test no earlier task creates.
- MAJOR: the full E2E suite is the only check of a task, or a check takes more than 30 seconds.

**7. Shared data.** Where several plans handle the same data, their changes to it must fit together.
- BLOCKER: one plan strips or changes data that another needs in its original form, and nothing keeps the
  original. MAJOR: this might happen.

**8. `CLAUDE.md`.**
- BLOCKER: the plan uses something it forbids, or ignores a security rule in it. A skipped required step or
  a file in the wrong place is BLOCKER or MAJOR, by effect.

**9. Open questions** (`## Open Questions` in `RESEARCH.md`).
- BLOCKER: one that the plan depends on has no recorded answer.

**10. Patterns** (`PATTERNS.md`).
- MAJOR: a task does not name the existing code it should follow, departs from it without a reason, names
  code that does not exist, or leaves out a shared pattern such as the auth middleware.

A check whose input does not exist is skipped, not passed.

## Lens report

- **Coverage:** a table with outcome, plan and tasks, and `COVERED`, `PARTIAL` or `MISSING`.
- **Skipped checks:** `<check>: SKIPPED (no <input> found)`, or "none". If there are any, say in the verdict
  that it covers only what was checked.
- If decisions were reduced: which ones, and the choice between full delivery and a split.

## Verdict

Any BLOCKER makes the verdict REVISE, otherwise any MAJOR makes it APPROVE-WITH-CHANGES, otherwise
APPROVE. MINOR is for suggestions. Completeness (0 to 10) is the share of outcomes that complete, wired and
checkable tasks fully cover.
