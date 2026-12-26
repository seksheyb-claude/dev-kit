---
description: Verify the phase in one pass — goal met, parts connect, requirements tested, running app works.
argument-hint: "[NN] [branch]"
gate: always
---
| Did step 6 write an AI eval contract for this phase? | Dispatch |
| --- | --- |
| No | One inline `Agent` call to `verifier`: "Verify phase <NN>" |
| Yes: `verifier` and `eval-auditor` | **Workflow script — mandatory.** `@references/workflows/verify-phase.workflow.mjs` |

**Model routing (before dispatch).** Per references/model-routing.md § The routing step, profile review: for the inline call, run `model-route.mjs --caller verify:phase --json` with `surface: "agent"` and pass `model` (unless `"inherit"`) and `effortParam` as `effort`; for the script, use surface "workflow", one descriptor per role, `--batch <file>`, and forward the output as `args.routing`.

`Workflow({ scriptPath: "<dev-kit-core>/references/workflows/verify-phase.workflow.mjs", args: { phase: "<NN>", branch, routing } })`; replace `<dev-kit-core>` with the output of the bare command `dev-kit-core-root`. A dead run resumes with `resumeFromRunId`.

Tell me the verdict, the gaps and any eval BLOCKER. A member that did not return has checked nothing: re-run it.

When the verdict is `passed`, run `dk-measure.mjs phase <M> <NN>`. If it is missing or fails, note that and go on: it never changes the verdict or blocks the phase.
