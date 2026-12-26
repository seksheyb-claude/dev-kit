# The pipeline: what each stage produces

`dk` takes a milestone through 16 stages, numbered 0 to 15. The
[RUNBOOK](../../plugins/dk/RUNBOOK.md) is the authority on order, commands and conditions. This guide says
what you get from each stage.

Part A (stages 0–4) runs once per milestone. Part B (stages 5–11) runs once per phase. Part C (stages 12–15)
closes the milestone. Paths follow [`docs/SITEMAP.md`](../SITEMAP.md).

## Gates

Each command declares its gate in its frontmatter.

| Declared as | What decides | Example |
|---|---|---|
| `gate: always` | Nothing. The step runs | Write the plan |
| `gate: auto` with `precondition:` | The state of the repo, including the options | No design system exists yet |
| `gate: verdict` with `on:` | The last verdict | Verification found `gaps_found` |
| `gate: operator` with `asks:` | You | Did the milestone change the deploy setup? |

`/dk:run --auto` stops at operator gates, session boundaries and preconditions that it cannot evaluate. `--sleep` takes
those answers from `.claude/dk-policy.yml`, and stops when there is none.

These stop every mode: a bad or missing verdict from a `blocking: true` command, a review that did not
finish, a gap that survived two fix cycles, `human_needed` with a check that cannot wait, a decision nobody answered, and a step that is
`BLOCKED`.

## Branches

A milestone lives on `milestone/<M>` in your main working tree until its PR merges. Build and fix tracks
use worktrees and merge back into it. After the merge, the last records go on `milestone/<M>-close`.

## Part A: once per milestone

### 0. Bootstrap

Commands: `/dk:bootstrap:init`, `/dk:bootstrap:constitution`, `/dk:bootstrap:intake` (once per repo with
existing code or documents), `/dk:bootstrap:converge` (after a `dk` update).

You get `docs/global/project/PROJECT.md`, `constitution.md` and the threat model `SECURITY.md` beside it,
and `docs/milestones/<M>/OPTIONS.md`. An existing repo also gets a recovered design, decision records, seed
requirements and one full security audit.

### 1. Requirements

Commands: `/dk:requirements:specify`, `/dk:requirements:market` (option), `/dk:requirements:scope-gate`
(blocking), `/dk:requirements:premortem` (option).

You get an approved `spec.md` under `docs/milestones/<M>/specs/`. One interview covers the problem, premises,
approach and requirements. Assumption mapping and backlog grooming run when the spec needs them. The scope
gate is the only product gate.

### 2. Architecture

Commands: `/dk:arch:design`, `/dk:arch:gate` (blocking).

You get `docs/global/architecture/SDD.md`, a decision record under `adr/` for each choice that is costly to reverse, and the lane plugins for this
stack. The plugins load in a new session.

### 3. Roadmap

Command: `/dk:roadmap:build <M>`. For a new product, domain or unproven technology, four researchers run
first. You get `ROADMAP.md`, with as few phases as the work allows and a risk level on each.

### 4. Design system

Command: `/dk:design:system`. It runs only for a project with a UI and no bound design system. You get
`docs/global/design/DESIGN.md`. Without the Claude Design tools, it offers to write that file without them. If it stops at a system-creation prompt, run it again with the id.

## Part B: once per phase

The roadmap marks each phase `small`, `normal` or `high`. You can change it. `high` covers authentication,
payments, data migration, secrets, new architecture and anything hard to undo.

| Step | `small` | `normal` | `high` |
|---|---|---|---|
| Discovery | skipped | a researcher or mappers, only if needed | the full set, in two waves |
| Plan checks | none | the plan gate | the plan gate and the engineering lens |
| Review | code review | code review | code review and security review |

A phase with a UI also gets a browser review and, from `normal` up, a design review. A diff on a critical sensitive path counts as `high`.

### 5. Discovery

Command: `/dk:discover:phase <NN>`. It refreshes the code graph first, when the graph is on for this phase.
It ends by asking you the decisions still open.
You get `CONTEXT.md` (your decisions and the unconfirmed assumptions), `RESEARCH.md` and `PATTERNS.md` in the
phase folder, for the parts that ran.

### 6. Phase specs

Command: `/dk:spec:phase`. Only for a phase with a UI or an AI system. You get `UI-SPEC.md`, `AI-SPEC.md`
or both.

### 7. Plan

Commands: `/dk:plan:write`, `/dk:plan:review`, `/dk:plan:gate`.

You get `<NN>-<MM>-PLAN.md` files in the phase folder. The gate runs an independent review, the complexity
scorer and a check of the plans against the spec. Wave 1 waits for `gate_passed: true`.

### 8. Build

Commands: `/dk:build:waves`, `/dk:build:adhoc` (only for tasks without a plan).

You get the code and one `SUMMARY.md` per plan. Each track names the lane skill for its work. Builders test
their own work, and tests run again after each merge. UI screens and their handoff are made beside wave 1.

### 9. Debug

Command: `/dk:debug:run <symptom>`, when a step fails. You get the cause, a fix, a regression test and an
entry in `docs/state/debug/knowledge-base.md`.

### 10. Review

Command: `/dk:review:cycle <NN> <branch>`. It reviews, fixes in one pass and re-checks, in 3 rounds at most.

You get records under `reviews/` in the phase folder. `code-review-gate` always reviews. `qa` joins when
the phase shipped UI, and `design-reviewer` too from `normal` up. `security-auditor` joins on `high`. An open P0 or P1 after round 3
stops the run and asks you. P3, P4 and older problems are listed, not fixed.

### 11. Verify

Command: `/dk:verify:phase <NN> <branch>`. One agent checks the goal, the connections, the tests and the
running app. `eval-auditor` runs beside it when the phase has an AI evaluation contract.

You get `VERIFICATION.md` with a verdict:

- `passed`: the phase is done. `dk-measure.mjs` records its numbers.
- `gaps_found`: `/dk:verify:remediate` builds the gaps and verifies again.
- `human_needed`: something only you can check is open. `/dk:verify:human` asks it at once if a later phase depends
  on it, otherwise in one list before the final gate.

When a phase passes, its requirements become `Complete` in `REQUIREMENTS.md`.

`/dk:verify:e2e` adds browser tests for changed user flows that have none, and skips itself otherwise. A flow that fails is a gap like any other.

## Part C: close the milestone

### 12. Final gate

Commands: `/dk:verify:human` (only if checks are waiting for you), `/dk:ship:infra` (only if deploy or infrastructure changed, or on the first deploy), then
`/dk:final:gate <URL>` (blocking, at every risk level).

The gate audits the security of every phase. A failed lane blocks like an open threat. It adds UI, developer experience, compliance and penetration
test lanes where they apply. Penetration tests need written authorization. You get the verdict in
`docs/milestones/<M>/reports/final-gate.json`.

### 13. Ship

Command: `/dk:ship:pr`. It asks before it pushes. It checks that the review covers the commits. You get an
open PR with the version and changelog entry. It does not merge.

### 14. Document and deploy

Commands: `/dk:docs:update`, then `/dk:ship:deploy`.

You get docs that match the diff. After your yes, the PR merges, deploys and gets a production health check.
On a problem, it offers a revert.

### 15. Operate and close

Commands: `/dk:close:operate` (only after a deployment), `/dk:close:product-loop` (option), `/dk:close:incident` (only in an incident),
`/dk:close:followups` (option), `/dk:close:routines`, `/dk:close:milestone <M>`.

You get an SLO review, a one-page `RETROSPECTIVE.md` with measurements, a checked vault and a tag. New
problems go to the backlog. Health and Sonar checks run as scheduled tasks.

## Models and effort

Each agent file sets its default model and effort. Lookup work uses a small model at low effort. Clear
steps use a middle model at medium effort. Planning and judging use the largest model at medium effort.
`small` lowers effort one step and `high` raises it one step, up to `high`. Security agents, `verifier` and
`code-review-gate` are never lowered. Build tracks are scored from the plan. The full rules are in
[`model-routing.md`](../../plugins/dev-kit-core/references/model-routing.md).
