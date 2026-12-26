---
description: Build the gaps verification found, then verify again until passed or human_needed.
gate: verdict
on: "verify:phase's verification returned gaps_found, its eval audit returned a BLOCKER, or I reported a verify:human item as failed"
---
If any gap in the verification report has `cycles: 2` or more, stop and bring those gaps to me. Do the same for an eval BLOCKER still open after two cycles.

The verifier wrote a gap plan beside the phase's other plans, with one `<task>` per gap or shared cause. Add a task in the same format for each eval BLOCKER and each human item I reported as failed; if there is no gap plan, create one at the next free plan number. Commit the report and the plan first, because build worktrees only see committed files.

Run the sprint-execution skill on that plan and nothing else, and take **keep** at the finishing-a-development-branch menu. Then dispatch `verifier` again for the phase as an inline `Agent` call, and `eval-auditor` after it if an eval BLOCKER was built.

**Model routing (before each dispatch).** Per references/model-routing.md § The routing step (Surface A), profile review: run `model-route.mjs --caller verify:remediate --json`; pass the returned `model` unless it is `"inherit"`, and `effortParam` as `effort`, or the matching effort prompt block if it is `null`.

Repeat until the verdict is `passed` or `human_needed` and no eval BLOCKER is open.
