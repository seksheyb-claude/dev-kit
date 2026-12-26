---
description: Performance pass first, then the two SLO reviewers together against real data.
gate: always
---
Dispatch the performance-engineer agent over what this milestone shipped, and wait for it — the SLO
review needs its real performance data, so nothing runs beside it. Once it returns, route the pair.

Model and effort: agent defaults, adjusted for this phase's risk per references/model-routing.md.

| SLO pair | Dispatch |
| --- | --- |
| **2 (normal run)** | **Workflow — mandatory.** `Workflow({ scriptPath: "<dev-kit-core>/references/workflows/slo-review.workflow.mjs", args: { perfReportRef, window } })` |
| 1 (re-run a dropped member) | Plain inline `Agent` call for that member only |

`scriptPath` needs a real filesystem path — run the bare command `dev-kit-core-root` and substitute
its output for `<dev-kit-core>`.

A dead run resumes via `Workflow({ scriptPath, resumeFromRunId })`. Step 13 set the SLOs on expected
traffic; this is the first real data. Say whether the burn rate survives the next milestone's
expected load, and whether each SLO is calibrated or merely loose.
