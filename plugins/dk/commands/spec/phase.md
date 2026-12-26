---
description: The phase spec chains — the AI/LLM eval chain and the UI chain, concurrently when the phase has both.
argument-hint: "[M] [NN] [NNN]"
gate: operator
asks: "Does this phase build an AI/LLM system needing an eval contract, have UI work, or both?"
---
Run whichever chains apply for milestone <M>, phase <NN>, spec <NNN>. When the phase has both, run them concurrently — they share no files, and each chain is internally sequential.

**AI chain.** framework-selector first and **alone** — it creates the spec file and the placeholders
every later agent writes into. No section of the spec is yours to hand-write.
If it returns `NEEDS_ANSWERS`, ask me those questions and dispatch it again with the answers.

Two preconditions before the pair: confirm AI-SPEC.md exists (framework-selector's output) — a missing file means it failed, and the pair must not fan out onto a skeleton neither of them created; and pass `includeUiChecker: true` only once ui-researcher has returned and UI-SPEC.md exists, since ui-checker riding this Workflow while the UI chain is still writing that file audits a half-written spec and comes back BLOCKED for reasons that are not the spec's. Otherwise pass `includeUiChecker: false`.

| Pair (domain-researcher + ai-researcher, +ui-checker if UI chain active) | Dispatch |
| --- | --- |
| 2 or more | **Workflow — mandatory.** `$(dev-kit-core-root)/references/workflows/spec-research-pair.workflow.mjs` |
| Exactly 1 | Plain inline `Agent` call |

Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.

`Workflow({ scriptPath: "<dev-kit-core>/references/workflows/spec-research-pair.workflow.mjs", args: { specPath, phase, includeUiChecker, uiSpecPath, routing } })`, with `routing` only for agents that differ from their default; resume via `resumeFromRunId`. `scriptPath` needs a real filesystem path — run the bare command `dev-kit-core-root` and substitute its output for `<dev-kit-core>`.

Then eval-planner last and alone. Step 11's eval-auditor audits these rubrics against what actually got built.

**UI chain.** The ui-researcher agent first, then the ui-checker agent against the UI-SPEC.md it produced — riding the AI pair's Workflow when that pair has not been dispatched yet, otherwise a plain inline `Agent` call after it. Either way ui-checker runs exactly once, and never before ui-researcher returns. Commit the finished specs.
