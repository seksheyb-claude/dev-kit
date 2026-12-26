---
name: writing-plans
description: Use when you have a spec or requirements for a multi-step task, before touching code. The canonical plan-authoring methodology and PLAN.md task format — invoked directly for interactive/standalone planning, and by the `planner` agent for pipeline-dispatched planning.
---

# Writing Plans

A plan gives a builder a goal, its limits and a check it can run. The builder chooses the steps.

This skill owns the plan body: the sections, the `<task>` block and `must_haves`. The `planner`
agent owns what surrounds it in the pipeline: frontmatter, the Parallel Execution Map, waves, the
threat model and file naming.

## Before writing

Read the spec and the code it touches. Plan from what the code does now, and cite what you relied on.

Write to `PHASE/<NN>-<MM>-PLAN.md`, where `PHASE/` = `docs/milestones/<M>/phases/<NN>-<slug>/` and
`<MM>` is the next unused number there. Work the path out from the phase you were given; use another
only when one is passed to you.

## Size

Plan size follows the work. One plan is one builder's job in one worktree, and a task is a piece with
its own check. Split when a piece can run in parallel on different files, must land before another, or
could be rejected without the rest. Keep setup, config and docs in the task that needs them. Follow
`${CLAUDE_PLUGIN_ROOT}/references/vertical-slice.md`: each plan leaves something usable, not a layer.

## Plan body

```markdown
<objective>
[The outcome, who it is for, and why]
</objective>

## Global Constraints
[Rules every task inherits: versions, limits, naming, exact copy. Quote exact values from the spec.
Omit the section if there are none.]

<context>
@path/to/file   [only what the builder needs; an earlier SUMMARY only if this plan uses its output]
</context>

<tasks>
[task blocks]
</tasks>

<success_criteria>
[What is true when the whole plan is done, and the command or action that shows it]
</success_criteria>
```

## Task block

```markdown
<task type="auto">
  <name>Task 1: Guests can cancel a booking</name>
  <files>
    - Modify: `src/bookings/service.ts`
    - Create: `src/bookings/cancel.ts`
    - Test: `tests/bookings/cancel.test.ts`
  </files>
  <action>
    Goal: a guest cancels from the booking page and the bed is free again (REQ-14, per D-03).
    Scope: booking page and API. Do not touch payments.
    Evidence: spec.md section 3; the refund flow in `src/refunds/service.ts:40-88`.
    Ask first: any database migration.
  </action>
  <verify>`npm test -- cancel` passes</verify>
  <done>The bed shows as free after a cancel, and a double click cancels once.</done>
  <complexity_signals>files: src/bookings/service.ts, src/bookings/cancel.ts, tests/bookings/cancel.test.ts; novelty: low; logic: medium; ambiguity: low; tests: new</complexity_signals>
</task>
```

Agents read these tags, so keep all of them.

- **`<files>`**: every file the task touches, including those it creates. Real paths, no globs.
- **`<action>`**: the four lines above. Cite the requirement and decision IDs the task delivers.
  Write `Ask first: nothing` when that is so. Add `Steps:` only where the order matters or an action
  is hard to undo, such as a migration, a deploy or a deletion.
- **`<verify>`**: a command that ends by itself, and what it should show. If the test does not exist
  yet, the task creates it. `${CLAUDE_PLUGIN_ROOT}/references/planning/required-tests.md` says what needs a test and
  what is a `<human-check>`, which verification collects.
- **`<done>`**: the results that make the goal true, including the edge cases that matter here.
- **`<interfaces>`** (optional): exact names and types this task takes from, or gives to, another
  task. Builders see only their own brief, so state anything two plans must agree on.
- **`<complexity_signals>`**: the vocabulary in `${CLAUDE_PLUGIN_ROOT}/references/complexity-signals.md`, judged from the
  work, not from the model you would like. If the operator named an effort for this work, append
  `; operator-effort: <level>`; otherwise leave the key out.

**Test-first tasks.** Where it helps, such as a bug fix or clear input and output rules, add
`tdd="true"` to the tag and a `<behavior>` block that lists the cases. The builder then writes the
failing test first. Other tasks need tests, not that order.

Settle what you can before you write: no "TBD", no "handle errors" without saying which. If only the
operator can answer something, ask or put it under `Ask first`.

## Must-haves

Work back from the goal. In the pipeline these go in frontmatter; standalone, under `## Must-Haves`.

- **truths**: what a user can observe when it works
- **artifacts**: the files that have to exist, and what each provides
- **key_links**: the connections that would break it if missing, such as page to API or API to table

## Check the finished plan

- Every requirement in the spec has a task that delivers it in full.
- Each artifact is created by a task, connected by a task, and reachable by a user or caller.
- Names and types match between tasks.

## Handoff

`sprint-execution` runs the plan. When you were invoked directly, give the user the path and ask
whether to start.
