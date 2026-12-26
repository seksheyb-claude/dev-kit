---
description: Plan the phase and diagram its wave/track dependency graph.
argument-hint: "[NN] [branch]"
gate: always
---
Use the `dev-kit-core:planner` agent for phase <NN>, naming <branch> as the integration branch; without one it is
`milestone/<M>`. Settle with me what it lists under "Your input needed", a phase split it recommends and any item
it left unplanned. Record each decision per $(dev-kit-core-root)/references/context-template.md, and if one
changes the plan, send it back to the planner. If nobody can answer one the plan depends on, end with
`decision_needed`. If the plan has more than one track, use the diagram skill for the wave/track
dependency graph. Commit what the planner left uncommitted, the diagram included.
If you name the next step, take it from `${CLAUDE_PLUGIN_ROOT}/RUNBOOK.md` for this phase's risk: a `small` phase has no plan gate.
Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.
