---
description: Automate end-to-end coverage for primary user flows this phase added or changed.
argument-hint: "[NN] [branch]"
gate: operator
asks: "Did this phase add or change primary user flows — flows an end user actually touches? Skipping is the correct outcome for a phase that changed none."
---
| Automation surfaces | Dispatch |
| --- | --- |
| Exactly 1 | One inline `Agent` call to `gate-automation` for phase <NN> on <branch> (default `milestone/<M>`) |
| **2 (Playwright and Maestro)** | **Workflow script — mandatory.** `$(dev-kit-core-root)/references/workflows/e2e-split.workflow.mjs` |

Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.

`Workflow({ scriptPath: "<dev-kit-core>/references/workflows/e2e-split.workflow.mjs", args: { phaseDir, branch, surfaces: ["playwright", "maestro"] } })`; replace `<dev-kit-core>` with the output of the bare command `dev-kit-core-root`. A dead run resumes with `resumeFromRunId`. Commit the flows and the reports.

**Session boundary** — save lessons that outlast the phase with the `vault-save` skill, and commit them. Then **back to step 5**; when every phase is done, continue to Part C.
