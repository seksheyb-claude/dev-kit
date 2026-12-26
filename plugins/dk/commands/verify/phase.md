---
description: Verify the phase in one pass — goal met, parts connect, requirements tested, running app works.
argument-hint: "[NN] [branch]"
gate: always
---
| Did step 6 write an AI eval contract for this phase? | Dispatch |
| --- | --- |
| No | One inline `Agent` call to `verifier`: "Verify phase <NN> on <branch>" |
| Yes: `verifier` and `eval-auditor` | **Workflow script — mandatory.** `$(dev-kit-core-root)/references/workflows/verify-phase.workflow.mjs` |

Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.

<branch> defaults to `milestone/<M>`. `Workflow({ scriptPath: "<dev-kit-core>/references/workflows/verify-phase.workflow.mjs", args: { phase: "<NN>", branch } })`; replace `<dev-kit-core>` with the output of the bare command `dev-kit-core-root`. A dead run resumes with `resumeFromRunId`.

Commit `VERIFICATION.md` after every pass, the first included. Tell me the verdict, the gaps, any eval BLOCKER and each eval dimension that could not be determined; an open eval BLOCKER makes the verdict `gaps_found`, whatever the verifier returned. A member that did not return has checked nothing: re-run it.

When the verdict is `passed`, run `dk-measure.mjs phase <M> <NN>` and commit the line it adds. If it is missing or fails, note that and go on: it never changes the verdict or blocks the phase.
