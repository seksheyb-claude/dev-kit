---
description: The phase spec chains — the AI/LLM eval chain and the UI chain, concurrently when the phase has both.
argument-hint: "[M] [NN] [NNN]"
gate: operator
asks: "Does this phase build an AI/LLM system needing an eval contract, have UI work, or both?"
---
Run whichever chains apply for milestone <M>, phase <NN>, spec <NNN>, side by side if both do. Each chain runs in order. Start agents by full name: `dev-kit-core:` for `ui-researcher`, `ui-checker` and `domain-researcher`, `dev-kit-data-ai:` for the others. If the phase has no `<NN>-*` folder in this milestone yet, create it as `<NN>-<slug>`, from its name in the roadmap. When an agent returns open questions or `NEEDS_ANSWERS`, ask me, record the answers per $(dev-kit-core-root)/references/context-template.md and dispatch it again with them; if nobody can answer one it cannot default, end with `decision_needed`.

**AI chain.** `framework-selector` alone, since it creates AI-SPEC.md and the sections the others fill. If the file is missing, it failed: stop this chain. Then `domain-researcher` and `ai-researcher` together. Then `eval-planner` alone; step 11's `eval-auditor` checks its rubrics against what was built.

**UI chain.** `ui-researcher`, then `ui-checker` on the finished UI-SPEC.md. On `BLOCKED`, give its issues to `ui-researcher` and check once more. Still blocked, or `ui-researcher` itself blocked: end with the verdict `BLOCKED`, show me the issues and stop; planning waits. On `APPROVED`, write `status: approved` into the spec. The first check may ride in the AI pair's Workflow if ui-researcher has already returned (`includeUiChecker: true`, otherwise `false`); if not, one inline `Agent` call.

The pair runs through its Workflow: `Workflow({ scriptPath: "<dev-kit-core>/references/workflows/spec-research-pair.workflow.mjs", args: { specPath, phase, includeUiChecker, uiSpecPath, routing } })`. Replace `<dev-kit-core>` with the output of `dev-kit-core-root`; a dead run resumes with `resumeFromRunId`.

Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md. Commit the finished specs.
