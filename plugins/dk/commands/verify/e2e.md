---
description: Automate end-to-end coverage for primary user flows this phase added or changed.
argument-hint: "[NN] [branch]"
gate: operator
asks: "Did this phase add or change primary user flows — flows an end user actually touches? Skipping is the correct outcome for a phase that changed none."
---
| Automation surfaces | Dispatch |
| --- | --- |
| Exactly 1 | One inline `Agent` call to `gate-automation` for phase <NN> on <branch> |
| **2 (Playwright and Maestro)** | **Workflow script — mandatory.** `@references/workflows/e2e-split.workflow.mjs` |

**Model routing (before dispatch).** Per references/model-routing.md § The routing step: one descriptor for `gate-automation`, profile review, surface "agent" or "workflow" to match the route; run `model-route.mjs --caller verify:e2e` (`--json` inline, `--batch <file>` for the script) and pass its output on the call, as `args.routing` for the script.

`Workflow({ scriptPath: "<dev-kit-core>/references/workflows/e2e-split.workflow.mjs", args: { phaseDir, branch, surfaces: ["playwright", "maestro"], routing } })`; replace `<dev-kit-core>` with the output of the bare command `dev-kit-core-root`. A dead run resumes with `resumeFromRunId`.

**Session boundary** — record anything worth keeping with the `learn` skill. Then **back to step 5**; when every phase is done, continue to Part C.
