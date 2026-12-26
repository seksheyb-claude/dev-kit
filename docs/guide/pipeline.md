# The pipeline — what each stage produces

`dk` walks a milestone through 16 stages, numbered 0–15 in
[`plugins/dk/RUNBOOK.md`](../../plugins/dk/RUNBOOK.md), which is the authority on order,
commands, and conditions. This guide restates it from a different angle: not "what
command do I type" but "what do I get for it, and why does that matter to the business."

Three parts: **Part A** (stages 0–4) runs once per milestone. **Part B** (stages 5–11) is
the per-phase loop, repeated once for every phase the roadmap produced. **Part C**
(stages 12–15) closes the milestone. Every artifact path below follows the canonical tree
in [`docs/SITEMAP.md`](../SITEMAP.md); no command in the corpus invents a path outside it.

## The three gate classes

Every conditional step in the pipeline is one of three kinds, declared in each command's
own frontmatter, so the runbook's prose and the orchestrator's logic both derive from the
same fact instead of drifting apart:

| Class | Declared as | What decides it | Example |
|---|---|---|---|
| **A — repo predicate** | `gate: auto` + `precondition:` | The state of the repo, including the milestone's options | "no design system exists yet" |
| **B — prior verdict** | `gate: verdict` + `on:` | What the previous command returned | "verify came back `gaps_found`" |
| **C — operator judgment** | `gate: operator` + `asks:` | A human call, not derivable from either | "is a product-direction call genuinely open?" |

`/dk:run --auto` resolves Class A and B on its own and stops only at Class C, or at a Class A
condition it cannot evaluate, such as a milestone option nobody has answered. `/dk:run
--sleep` resolves Class C from `.claude/dk-policy.yml` when a valid answer exists, and hard-stops
when it doesn't. `blocking: true` on any of the three means that a bad verdict — `REVISE`, `BLOCKER`,
`UNSOUND`, `gate_passed: false`, a review or a gap that ran out of rounds — or no verdict at all halts
every mode, sleep included. So does `human_needed`, from any command. There
is no mode that walks past a blocking failure; that is the one rule every driving style
shares.

## Branches

A milestone lives on one branch, `milestone/<M>`, from its first step to its pull request, in your main
working tree. Each step commits the documents it wrote. Build and fix tracks work in their own worktrees and
are merged into it. After the merge, the deploy report, the retrospective, the backlog and the vault go on
`milestone/<M>-close`, which reaches the default branch through one small PR when the milestone closes.

## Part A — once per milestone

### Bootstrap
Commands: `/dk:bootstrap:init`, `/dk:bootstrap:constitution`, `/dk:bootstrap:intake` *(once per repo,
only with existing code or documents)*, `/dk:bootstrap:converge` *(after a plugin update)*.

In: a product idea, or an existing repo to adopt (`--here`). Out: `docs/global/project/PROJECT.md`
(identity, goals, product principles), `docs/global/project/constitution.md` (versioned governing
principles), `docs/global/project/SECURITY.md` (threat model) and `docs/milestones/<M>/OPTIONS.md`. An
adopted repo also gets its recovered SDD and ADRs, seed requirements, a code graph when that option is
on, and one full security baseline from `cso`.

**Milestone options.** You are asked once per milestone which optional steps you want: `market`,
`premortem`, `product-loop` and `followups` are `on` or `off`, and `graph` is `on`, `off` or `compare`,
which alternates phases so that the effect of the code graph can be measured. An option with no answer
is asked when its step comes up; without an answer the graph stays off. A command you type yourself always runs.

Business value: this stage turns "we have an idea", or "we have a codebase nobody wrote down", into
something the later gates can check work against.

### Requirements
Commands: `/dk:requirements:specify`, `/dk:requirements:market` *(option)*, **the scope gate** —
`/dk:requirements:scope-gate` (**blocking**), `/dk:requirements:premortem` *(option)*.

In: one line about the product, or the backlog's Now and Next items. Out:
`docs/milestones/<M>/specs/<NNN>-<slug>/spec.md`, approved by you. One interview covers the problem, the
premises, the approach and the requirements; a product diagnostic or a go/no-go validation is there when
the idea itself is in doubt. Assumption mapping and backlog grooming run when the spec needs them.
Market research goes to `docs/milestones/<M>/research/`.

Business value: the scope gate is the only product and strategy gate in the pipeline. It stops you
building the wrong thing before a line of code exists. A `REVISE` or `BLOCKER` here is cheaper than the
same finding six stages later.

### Architecture
Commands: `/dk:arch:design`, **the architecture gate** — `/dk:arch:gate` (**blocking**).

In: the approved spec. Out: `docs/global/architecture/SDD.md` (internal system design) and ADRs under
`docs/global/architecture/adr/`, plus the lane plugins enabled for this stack. `dev-kit-infra` is always one
of them, because shipping and operating need it.

Business value: an `UNSOUND` verdict means the technical foundation is wrong, and every phase built on it
would inherit that. Here it is a design-doc edit; in stage 8 it is a rewrite.

### Roadmap
Command: `/dk:roadmap:build <M>`. For a new product, a new domain or an unproven technology, four
project-researchers cover stack, features, architecture and pitfalls first. Otherwise the roadmapper
works alone.

Out: `docs/milestones/<M>/ROADMAP.md`, the milestone split into phases, each with a risk level.

Business value: turns a large goal into shippable phases, each small enough to plan, gate and verify on
its own. The rest of the pipeline works on that unit.

### Design system
*(Only if this project has UI and no design system yet; runs once ever.)* Command: `/dk:design:system`.
If it stops at a system-creation prompt, run it again with the id of the created system.

Out: `docs/global/design/DESIGN.md`, the source of truth for every later UI phase.

Business value: one design decision instead of one per phase, so that every screen looks like the same
product.

## Part B — the per-phase loop (repeats once per phase)

The work each phase gets follows its risk. The roadmapper writes `**Risk:** small`, `normal` or
`high` with a reason in each phase entry, and you can change it. `high` covers authentication,
payments, data migration, secrets, new architecture, and anything hard to undo; `small` is a few
files with no sensitive path; the rest is `normal`.

| | `small` | `normal` | `high` |
|---|---|---|---|
| Discovery | skipped | a researcher or mappers, only if needed | full set, both waves |
| Plan checks | none | the plan gate | the plan gate and the engineering lens |
| Review | one review | one review, one re-check | review plus security, up to 3 rounds |

A diff that touches a critical sensitive path is reviewed as `high` whatever the line says. The
scope, architecture and final gates block at every level.

### Discover
Command: `/dk:discover:phase <NN>` *(not on `small`)*.

In: the phase's slice of the roadmap. It refreshes the code graph first, when the graph is on for this
phase. On `normal`, a researcher runs when the phase needs outside knowledge, such as a new library, and
mappers run when the repo is large and this part has not been mapped. `high` runs four mappers, the
assumptions analyzer and the researcher, then the pattern mapper and one advisor per open decision.

Out: `docs/milestones/<M>/phases/<NN>-<slug>/CONTEXT.md`, `RESEARCH.md` and, on a `high` phase,
`PATTERNS.md`, for the parts that ran.

Business value: planning knows what the codebase looks like where the phase lands, without paying for
research that a familiar change does not need.

### Phase specs
*(Only if the phase builds an AI/LLM system needing an eval contract, or ships UI.)*
Command: `/dk:spec:phase`.

Out: `docs/milestones/<M>/specs/<NNN>-<slug>/AI-SPEC.md` and/or
`docs/milestones/<M>/phases/<NN>-<slug>/UI-SPEC.md`.

Business value: an AI feature without an eval contract, or a UI phase without a spec, gets
built once and re-argued about forever afterward. This stage front-loads that argument.

### Plan
Commands: `/dk:plan:write`, `/dk:plan:review` *(on `high`, or when you name a lens)*, **the plan
gate** — `/dk:plan:gate` *(not on `small`; **blocking** when it runs)*.

Out: `PHASE/<NN>-<MM>-PLAN.md` — the one canonical plan path. The gate runs an independent plan
review, the deterministic complexity scorer, and a spec-to-plan consistency check before Wave 1 may
start. A `high` phase also gets the engineering lens; design, devex and goal-backward are there when
you ask for them.

Business value: the most expensive rework this pipeline prevents is a wave built against a plan
nobody checked. A `small` phase skips the check because redoing it costs less than checking it.

### Build
Commands: `/dk:build:waves`, `/dk:build:adhoc` *(conditional)*.

Out: the phase's code, plus per-track summaries at `PHASE/<NN>-<MM>-SUMMARY.md`. Each track's brief names
the lane skill for its surface, and you see that mapping before dispatch. When the phase ships UI, the
screens and their handoff are made beside the first wave, and UI tracks wait for them.

Business value: this is the only stage that produces working software. The builder runs the tests on each
task and after each merge; review happens once, in its own stage.

### Debug
*(As needed — any time a step reports a failure.)* Command: `/dk:debug:run <symptom>`.

Out: an entry in `docs/state/debug/knowledge-base.md`, and a fix.

Business value: root-causes a failure instead of patching the symptom, and returns you to
exactly where you were in the pipeline rather than derailing the run.

### Review
Command: `/dk:review:cycle <NN> <branch>` — one review of the whole diff, one fix pass, one re-check
of the fixes. At most 3 rounds, counting the first.

Out: `PHASE/reviews/round-<R>/findings.md`, `findings.json`, `fixes.json`, and — folded in
when this phase shipped UI — `UI-REVIEW.md`.

Business value: `code-review-gate` always reviews; `design-reviewer` and `qa` join when the phase shipped
UI, and `security-auditor` when risk is `high`. Only an open P0 or P1 starts another round, and one
still open after round 3 stops the pipeline and comes to you. P3, P4 and bugs that were there before
the change are listed, never silently dropped or fixed.

### Verify
Command: `/dk:verify:phase <NN>` — one read-only pass by one agent, `verifier`: the goal is met, the
parts connect, requirements have tests, and the running app works. `eval-auditor` runs beside it only
when the phase has an AI eval contract.

Out: `PHASE/VERIFICATION.md` with a verdict of `passed`, `gaps_found` or `human_needed`. Gaps go to
`/dk:verify:remediate`, which builds them and verifies again; the same gap surviving two cycles comes
to you. When the phase passes, at once or after gaps and human checks, `dk-measure.mjs` adds a line to
`docs/state/baselines/phase-metrics.jsonl`: time, tokens, agents, findings, gaps, risk, and whether the
code graph was on.

Business value: this is the stage that converts "the tasks in the plan are marked done"
into "the goal the phase was written to achieve is actually met, with evidence."
`human_needed` is never treated as a pass: it is blocking, and `/dk:verify:human` hands
back the exact list a person has to look at, then records who confirmed each item and when.

## Part C — close the milestone

### Final gates
Command: `/dk:final:gate <URL>` (**always runs, blocking, at every risk level**) — a security audit of
every phase, judged against the project threat model in `docs/global/project/SECURITY.md`, runs
beside conditional lanes: UI *(if the milestone shipped UI)*, devex *(if it shipped an
API/CLI/SDK)*, compliance *(if regulated data is in scope)*, pentest *(only with written
authorization)*.

Out: `PHASE/reviews/SECURITY.md` per phase, and the gate verdict with the commit it covers in
`docs/milestones/<M>/reports/final-gate.json`.

Business value: the milestone-wide gate. Open security threats block the ship regardless
of how clean every phase-level review already looked. This is deliberately the one place
that re-checks everything at once, not per phase, because a set of individually-safe
phases can still combine into an unsafe milestone.

### Ship
Command: `/dk:ship:pr`. `/dk:ship:infra` *(only if infrastructure or deployment changed)* runs earlier,
before the final gate.

Out: an open pull request, not merged yet, with the version and changelog entry in it. It asks before it
pushes, and the first time also for the deploy settings. Ship does not review again: it checks that the
last review covers the commits it pushes, and has `code-review-gate` look once at any code no review has
seen.

Business value: separates "ready to ship" from "merged and deployed", so that the next stage can document
the real diff before it lands.

### Document and deploy
Commands: `/dk:docs:update` on the open PR, then `/dk:ship:deploy`.

Out: docs that match the diff, public API docs included, each claim checked against the code; then, after
your yes, the merged and deployed PR with production health checked, or a revert.

Business value: the docs are written and checked while the PR is still open, not reconstructed from
memory, and nothing merges without a readiness report.

### Operate and close
Commands: `/dk:close:operate`, `/dk:close:product-loop` *(option)*, `/dk:close:incident` *(only during an
incident)*, `/dk:close:followups` *(option)*, `/dk:close:routines` *(to schedule maintenance)*, finally
`/dk:close:milestone <M>`.

Out: an SLO review on real traffic, `docs/milestones/<M>/RETROSPECTIVE.md` in one page with the
milestone's measurements, a checked vault, the milestone pointer moved forward, and a tag on the merge
commit. Performance problems found here go to the backlog; no code changes after the merge. The health report is a
weekly routine, beside the Sonar check, not a step.

Business value: closes the loop from "we shipped it" to "we know whether it is healthy and what we would
do differently", and moves the pointer only once nothing is on fire.

## Cost & model economics

Each agent file sets a default model and effort: finding or moving information uses haiku at low effort,
clear steps use sonnet at medium, and deciding, planning or judging uses opus at medium. The phase's risk
then adjusts the effort: `small` lowers it one step, `high` raises it one step, and nothing goes above
`high`. The security agents, `verifier` and `code-review-gate` are never lowered. A model or effort that
you name wins over all of this. Build tracks are scored one by one from the signals in the plan. The rules
are in [`references/model-routing.md`](../../plugins/dev-kit-core/references/model-routing.md).
