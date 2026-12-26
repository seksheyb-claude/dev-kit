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

`Workflow({ scriptPath: "<dev-kit-core>/references/workflows/e2e-split.workflow.mjs", args: { phaseDir, branch, surfaces: ["playwright", "maestro"] } })`; replace `<dev-kit-core>` with the output of the bare command `dev-kit-core-root`. A dead run resumes with `resumeFromRunId`.

Record the result in the phase's VERIFICATION.md and end with its verdict, the first that applies:
- `gaps_found`: a surface has `local_pass: "false"`, or an entry in `missing_coverage`. Set `status` to it and add each failing or missing flow to `gaps` with a new `gap_id`, the truth it breaks, `cycles: 0`, and its test command as `done_when`.
- `human_needed`: `local_pass` is `"could_not_determine"`, or a surface returned nothing after a re-run. Set `status` to it and add the flow to `human_verification`, with the reason.
- `passed`: anything else. An unknown CI result is only reported. Run `dk-measure.mjs phase <M> <NN>` again and commit the line.
Commit the flows, the reports and VERIFICATION.md.
