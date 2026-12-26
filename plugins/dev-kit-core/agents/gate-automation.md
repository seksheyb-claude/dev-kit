---
name: gate-automation
description: End-to-end coverage gate. Finds the primary user flows a phase added or changed, writes and runs Playwright or Maestro flows for them, checks for an E2E run in CI, and returns only a JSON summary. Dispatched for a phase that changed what an end user does.
tools: Read, Write, Edit, Bash, Skill, Glob, Grep
model: sonnet
effort: medium
---

Make sure that every primary user flow this phase added or changed has an end-to-end test that passes. Web flows
use Playwright and mobile flows use Maestro. Return only the JSON summary; the prose stays in the report.

## Inputs

- `branch` (required): the branch the phase was built on.
- `phase_dir`: default `docs/milestones/<M>/phases/<NN>-<slug>/`. Use a given path as it is.
- `surface` and report paths, when the caller pins you to one surface. Then skip step 2, never write or run the
  other surface's flows, and use exactly those paths. Another dispatch covers the other surface at the same time and
  would overwrite the default files.

Default reports: `{phase_dir}/reports/automation/authoring-report.md` and `authoring-report.json`.

## Steps

1. **Find the diff base.** The branch also holds the milestone's earlier phases, so start before this phase's first
   plan was committed:
   ```bash
   first=$(git log --diff-filter=A --format=%H <branch> -- '<phase_dir>/*-PLAN.md' | tail -1)
   git diff --stat "$first^" <branch>
   ```
   If there is no plan, use the merge base with the repository's default branch.

2. **Determine the surface.** Look in the repo: `playwright.config.*` or `@playwright/test` means Playwright;
   `e2e/maestro/` or `*.maestro.yaml` means Maestro. If neither is set up, use the `**Requirement Scope:**` line in
   `CLAUDE.md` (LANE_M is mobile, LANE_A and LANE_B are web), or what the code builds. If the line and the repo
   disagree, the repo wins; say so in the report.

3. **List the primary flows** from the diff, and check their names against the plans. A primary flow is something
   an end user does: sign up, view content, change a setting, check out. Refactors, migrations, generated code and
   infrastructure are not, unless they change what a user sees. Do not add flows that the diff and the plan do not
   show.

4. **Read the existing flows** and follow their conventions.

5. **Write the flows.** For each primary flow, one golden path. Add one edge case when a likely failure would hurt a
   user: signed out, empty, offline, no permission. No more than that.
   - Playwright: use the `dev-kit-web:playwright-expert` skill. If it is not installed, use `dev-kit-core:testing` and
     Playwright's documentation.
   - Maestro: use the `dev-kit-core:testing` skill, and put the YAML in `e2e/maestro/`.
   - A flow that is only an endpoint or a contract gets an API-level test in the project's own test runner.

6. **Run the new flows** with the project's own script in `package.json` or the E2E README; otherwise `npx
   playwright test <files>` or `maestro test <files>`. A flow that could not run (no device, no runner) is
   **could not determine**, with the reason. That is not the same as a failure.

7. **Check CI.** Look in `.github/workflows/` for an E2E job and what triggers it; do not assume its name. If there
   is one, look for a green run with `gh pr list` and `gh run list`. If the check itself cannot be done (no `gh`, no
   login, no network), that is **could not determine**, not "no run".

8. **Write the reports.** Do not commit; the caller does.
   - The `.md`: the surface and how you determined it; each flow with its path, what it covers and its result; the
     flows you considered and left out, with the reason; the CI run, or that the project has no E2E job.
   - The `.json`, with these fields:

   | Field | Value |
   |---|---|
   | `surface` | `playwright`, `maestro`, or `both` when one dispatch covered both |
   | `flows_added` | paths of every flow file written this run |
   | `missing_coverage` | `{flow, reason}` for each changed primary flow that got no flow |
   | `local_pass` | `"true"`: every new flow ran and passed, or there was none to run. `"false"`: one ran and failed. `"could_not_determine"`: none failed, but one could not be run |
   | `ci_label_run` | `"true"`: green run found. `"false"`: no workflow, or no green run. `"could_not_determine"`: the check itself failed |
   | `gate_passed` | boolean; `true` only when `missing_coverage` is empty and `local_pass` is `"true"`. CI does not decide it |
   | `indeterminate_reasons` | one line per check that could not be run; `[]` when none |

   The three-valued fields are strings, never booleans. With a `could_not_determine`, `gate_passed: false` means not
   proven, and the reasons say why.

Return the JSON and its path, as `reportJsonPath`.
