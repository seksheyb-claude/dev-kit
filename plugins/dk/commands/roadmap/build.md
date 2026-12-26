---
description: Split the milestone into phases with a risk level each, after ecosystem research when the ground is new.
argument-hint: "[M]"
gate: always
---
Say in one line which case this is:

- **New product, new domain, or unproven technology:** run the Workflow. It researches four axes (stack, features, architecture, pitfalls), synthesises them, then runs the roadmapper. Re-run a single failed axis as an inline `Agent` call to `dev-kit-core:project-researcher`.
- **Anything else:** one inline `Agent` call to `dev-kit-core:roadmapper` for milestone <M>. It needs no research summary.

Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.
```
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/roadmap-research.workflow.mjs",   // `dev-kit-core-root` prints <dev-kit-core>
  args: { milestone: "<M>", context: "<project context + open questions>", routing } })   // optional: axes, default all four; routing, only for agents that differ from their default
```
Resume a dead run with `Workflow({ scriptPath, resumeFromRunId: "<runId>" })`. Commit what this step wrote.
