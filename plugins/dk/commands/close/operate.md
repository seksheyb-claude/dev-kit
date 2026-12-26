---
description: Performance report first, then the two SLO reviewers together against real data.
gate: always
---
Work on `milestone/<M>-close`. Dispatch the `dev-kit-core:performance-engineer` agent over what this milestone shipped, to measure
and report only: no code changes, because the PR has merged. Wait for it — the SLO review needs its data. Put each
problem worth fixing in the backlog. Then route the pair.

Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.

| SLO pair | Dispatch |
| --- | --- |
| **2 (normal run)** | **Workflow — mandatory.** `Workflow({ scriptPath: "<dev-kit-core>/references/workflows/slo-review.workflow.mjs", args: { perfReportRef, window } })` |
| 1 (re-run a dropped member) | Plain inline `Agent` call for that member only, as `dev-kit-core:<name>` |

`scriptPath` needs a real filesystem path — run the bare command `dev-kit-core-root` and substitute its output for
`<dev-kit-core>`. A dead run resumes via `Workflow({ scriptPath, resumeFromRunId })`. Step 12 set the SLOs on
expected traffic; this is the first real data. Say whether the burn rate survives the next milestone's expected
load, and whether each SLO is calibrated or merely loose. Commit the reports and the backlog.
