---
description: Automate end-to-end coverage for primary user flows this phase added or changed.
argument-hint: "[NN] [branch]"
gate: auto
precondition: awk -v p="<NN>" 'BEGIN{sub(/^0+/,"",p)} /^#/{f=0} /^#+ Phase /{n=$3; sub(/:.*/,"",n); sub(/^0+/,"",n); f=(n==p); if(f)s=1} f && /^[*][*]UI hint.*yes/{u=1} END{if(!s)exit 2; exit !u}' docs/milestones/<M>/ROADMAP.md 2>/dev/null
asks: "Did this phase add or change primary user flows — flows an end user actually touches? Skipping is the correct outcome for a phase that changed none."
---
Decide first, from the phase's diff and its tests: does a primary user flow that it added or changed lack a browser test that checks the result, not only the page it leads to? If none does, end with `skipped`, naming the tests that cover the flows. Ask me only when the evidence does not settle it, with your recommendation.

| Automation surfaces | Dispatch |
| --- | --- |
| Exactly 1 | One inline `Agent` call to `dev-kit-core:gate-automation` for phase <NN> on <branch> (default `milestone/<M>`) |
| **2 (Playwright and Maestro)** | **Workflow script — mandatory.** `$(dev-kit-core-root)/references/workflows/e2e-split.workflow.mjs` |

Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.

`Workflow({ scriptPath: "<dev-kit-core>/references/workflows/e2e-split.workflow.mjs", args: { phaseDir, branch, surfaces: ["playwright", "maestro"] } })`; replace `<dev-kit-core>` with the output of the bare command `dev-kit-core-root`. A dead run resumes with `resumeFromRunId`.

Record the result in the phase's VERIFICATION.md and end with its verdict, the first that applies:
- `gaps_found`: a surface has `local_pass: "false"`, or an entry in `missing_coverage`. Set `status` to it and add each failing or missing flow to `gaps` with a new `gap_id`, the truth it breaks, `cycles: 0`, and its test command as `done_when`.
- `human_needed`: `local_pass` is `"could_not_determine"`, or a surface returned nothing after a re-run. Set `status` to it and add the flow to `human_verification`, with the reason and `needed_before: next-phase`. Also when an older human item is still open.
- `passed`: anything else. An unknown CI result is only reported.
Do what `${CLAUDE_PLUGIN_ROOT}/RUNBOOK.md` § Closing a phase says for the verdict. Commit it with the flows, the reports and VERIFICATION.md.
