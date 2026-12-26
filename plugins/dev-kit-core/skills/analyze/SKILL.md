---
name: analyze
description: Read-only consistency check of a phase's plans against the spec and the constitution, before the build. Finds uncovered requirements, contradictions, ambiguity and duplication. Use when the user says "analyze the spec", "analyze the plan", "check consistency", "audit the artifacts" or "find gaps between spec and plan", or as part of the plan gate.
---

# Analyze

Compare the spec, the phase's plans and the constitution, and report where they disagree or leave
something out. Change no files. A CRITICAL finding stops the plan gate.

This is the one check of requirement coverage and of the constitution. Architecture, dependencies and
the complexity columns belong to `gate-plan-review`.

## Inputs

A path in the prompt wins over these defaults.

| Input | Default |
|---|---|
| Spec | `docs/milestones/<M>/specs/<NNN>-<slug>/spec.md` |
| Plans | Every `docs/milestones/<M>/phases/<NN>-<slug>/<NN>-*-PLAN.md`. Read all of them, even if you are pointed at one. Their `<task>` blocks count together |
| Roadmap | `docs/milestones/<M>/ROADMAP.md`, only for the phase's `**Requirements:**` line |
| Constitution | `docs/global/project/constitution.md` |

If the spec or the plans are missing, stop and name the step that writes them: `specify`, or the
`planner` agent. A missing constitution is not fatal: note it and skip that pass. Skip any slot in it
that still holds its `[TOKEN]`: it is undecided.

**Phase scope.** The spec covers the whole milestone. Only the IDs on the phase's `**Requirements:**`
line can be uncovered here; never report another phase's requirement. If the roadmap or the line is
missing, use the IDs in the plans' `requirements` frontmatter and report the missing line as MEDIUM.

## Passes

Use these names in the Category column; the plan gate accepts no others.

| Category | Look for |
|---|---|
| Duplication | Near-duplicate requirements. Say which wording to keep |
| Ambiguity | Terms such as "fast" or "secure" with no measure; TODO, `???` and other placeholders |
| Underspecification | A requirement with no object or outcome; a story without acceptance criteria; a task that uses a file or component nothing defines |
| Constitution | A requirement or plan that conflicts with a MUST; a section or quality gate the constitution demands that is missing. Never reinterpret a principle to make it fit. Changing one is separate work, with the `constitution` skill |
| Coverage | A requirement (FR, NFR, REQ or `US-xxx` ID) in the phase scope with no task, or with tasks that deliver only part of it; a task with no requirement; a success criterion that needs work, such as a load test, with no task. Read what the task does, not only the ID it cites. Leave out business results that can only be measured after launch |
| Inconsistency | One concept under several names; data the plan uses and the spec does not have, or the reverse; an order of tasks that cannot work; requirements that contradict each other |

## Severity

| Severity | For |
|---|---|
| CRITICAL | A conflict with a constitution MUST; a core part of the spec missing; a requirement in the phase scope that is uncovered or only partly covered |
| HIGH | Duplicate or conflicting requirements; an ambiguous security or performance target; an acceptance criterion that cannot be tested |
| MEDIUM | Terminology drift; a success criterion with no task; an underspecified edge case |
| LOW | Wording |

## Report

Reply with the report; write no file. If a caller gave you a schema, return that instead.

- **Findings:** a table with ID, Category, Severity, Location(s), Summary and Recommendation. The ID is
  the category's initial and a number; a constitution finding starts with `X`, because Coverage uses
  `C`. At most 50 rows, most severe first; count the rest in one line.
- **Coverage:** requirement, tasks that cover it, notes. Then the tasks that map to nothing.
- **Totals:** requirements in scope, tasks, coverage in percent, critical findings.
- **Next:** what to fix and with which skill or agent. Fix CRITICAL findings before the build.

If a person is there, offer to draft the edits for the top findings. Apply none without a yes.
