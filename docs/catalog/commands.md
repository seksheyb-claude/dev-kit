# Commands

The [RUNBOOK](../../plugins/dk/RUNBOOK.md) gives the order and conditions of the `/dk:` commands.

## Bootstrap

- **`/dk:bootstrap:init`**: Creates a new project, or adopts the current repo with `--here`.
- **`/dk:bootstrap:constitution`**: Starts the milestone branch, writes the constitution and `PROJECT.md`, and records the options.
- **`/dk:bootstrap:intake`**: Once per repo with existing code or documents: recovers design, requirements and a security baseline.
- **`/dk:bootstrap:converge`**: After a plugin update, removes or refreshes old copies in the project.

## Requirements, architecture and roadmap

- **`/dk:requirements:specify`**: One interview that ends in the approved spec.
- **`/dk:requirements:market`**: Market research for the milestone. Option `market`.
- **`/dk:requirements:scope-gate`**: The product and scope gate. Blocking.
- **`/dk:requirements:premortem`**: Pre-mortem of the spec. Option `premortem`.
- **`/dk:arch:design`**: Writes the design and enables the lane plugins it needs.
- **`/dk:arch:gate`**: The architecture gate. Blocking.
- **`/dk:roadmap:build`**: Splits the milestone into phases with a risk level each.
- **`/dk:design:system`**: Creates or binds the design system, until one is bound.

## Phase loop

- **`/dk:discover:phase`**: Discovery sized to the phase's risk.
- **`/dk:spec:phase`**: AI evaluation spec, UI spec, or both.
- **`/dk:plan:write`**: Plans the phase and draws the wave graph.
- **`/dk:plan:review`**: Engineering lens for a high-risk plan. Other lenses on request.
- **`/dk:plan:gate`**: Gate before the build. Blocking. Small phases skip it.
- **`/dk:build:waves`**: Builds the phase in waves of parallel tracks.
- **`/dk:build:adhoc`**: Runs independent tasks that have no written plan.
- **`/dk:debug:run`**: Finds the cause of a failure and adds a regression test.
- **`/dk:review:cycle`**: Review, one fix pass and re-check, at most 3 rounds. Blocking.
- **`/dk:review:once`**: One review of the current diff, outside the phase review.
- **`/dk:verify:phase`**: One verification pass over goal, connections, tests and app.
- **`/dk:verify:human`**: Records your answers to the items only a person can check.
- **`/dk:verify:remediate`**: Builds the gaps and verifies again. Blocking.
- **`/dk:verify:e2e`**: Automates changed user flows with Playwright or Maestro.

## Close the milestone

- **`/dk:ship:infra`**: Runs the infrastructure skills over the deploy setup.
- **`/dk:final:gate`**: Security, plus the other lanes that apply. Blocking.
- **`/dk:ship:pr`**: Opens the PR. Does not merge.
- **`/dk:docs:update`**: Updates and checks docs on the open PR.
- **`/dk:ship:deploy`**: Merges after your yes, deploys and checks production.
- **`/dk:close:operate`**: Measures performance and reviews the SLOs.
- **`/dk:close:product-loop`**: Checks step 1 assumptions against usage data. Option `product-loop`.
- **`/dk:close:incident`**: Responds to a production incident.
- **`/dk:close:followups`**: Turns repeated work into a skill and rehearses a failure. Option `followups`.
- **`/dk:close:routines`**: Sets up scheduled cloud maintenance.
- **`/dk:close:milestone`**: Retrospective, vault check, close PR and tag.

## Orchestrator

- **`/dk:run`**: Walks the RUNBOOK in `--manual`, `--auto` or `--sleep` mode.
- **`/dk:runbook`**: Prints the RUNBOOK.
- **`/dk:status`**: Shows where `/dk:run` stopped.

## `dev-kit-core` commands

Use these for one-off work.

- **`/dev-kit-core:debug`**: Sends a bug or failing test to the `debugger` agent.
- **`/dev-kit-core:health`**: Runs the `health-reporter` dashboard.
- **`/dev-kit-core:plan-review`**: Runs `plan-reviewer`, one lens each, in parallel.
- **`/dev-kit-core:qa`**: Runs the `qa` agent, with report-only on request.
- **`/dev-kit-core:retro`**: Runs the `retro` agent.
- **`/dev-kit-core:review`**: Runs `code-review-gate` on the current diff.
- **`/dev-kit-core:security-audit`**: Runs `security-auditor`, one per phase for a whole milestone.
- **`/dev-kit-core:verify`**: Runs the `verifier` agent on a phase, plan or goal.
