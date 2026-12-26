---
description: Build the gaps verification found, then verify again until passed or human_needed.
gate: verdict
on: "the last verdict is gaps_found, from verify:phase, verify:human or verify:e2e; an open eval BLOCKER or a failed human item counts as gaps_found"
blocking: true
---
If any gap in the verification report has `cycles: 2` or more, stop with `gaps_found` and bring those gaps to me. Do the same for an eval BLOCKER still open after two cycles.

The verifier wrote a gap plan beside the phase's other plans, with one `<task>` per gap or shared cause. Add a task in the same format for each eval BLOCKER, each gap that verify:e2e added and each human item I reported as failed; if there is no gap plan, create one at the next free plan number. Commit the report and the plan first, because build worktrees only see committed files.

Run the sprint-execution skill on that plan and nothing else, on `milestone/<M>`, and take **keep** at the finishing-a-development-branch menu. Then dispatch `dev-kit-core:verifier` again for the phase as an inline `Agent` call, and `dev-kit-data-ai:eval-auditor` after it if an eval BLOCKER was built.

Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.

Repeat until the verdict is `passed` or `human_needed` and no eval BLOCKER is open. After each verification, do what `${CLAUDE_PLUGIN_ROOT}/RUNBOOK.md` § Closing a phase says for its verdict, and commit that with the report.
