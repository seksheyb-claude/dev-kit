# Architecture — how dev-kit fits together

This is the technical map of the corpus: the four asset types, model and effort, parallel
execution, plan review, and state. Read [`docs/guide/pipeline.md`](pipeline.md) first for
what the pipeline produces; this doc is how it produces it.

## 1. The four asset types

- **Skills carry all methodology and knowledge**, injected in-session into whatever agent
  is running. One canonical home per capability — a skill is never restated in two places.
- **Agents are thin isolation wrappers** — identity, tool grants, an output contract —
  used only where fresh context, a distinct model/effort, or parallel fan-out is actually
  needed. Agents *reference* skills, never restate them. The file's
  frontmatter sets the default model and effort (§2).
- **Commands are logic-free stubs** dispatching an agent or skill for manual, one-off use.
  If a command body needs more than a dozen lines, that's a defect in the underlying
  asset, not a reason to grow the command — `scripts/checks/pipeline-command-guards.sh`
  enforces a 12-line ceiling on every step command's body.
- **`dk` is the cross-session sequencer** — the orchestration layer that walks the 16
  stages, survives a `/clear`, and governs manual/auto/sleep driving modes. It is
  additive, never load-bearing: every one of its 40 commands runs standalone, cold, out of
  order, with no state files present. Only `/dk:run` and `/dk:status` are permitted to read
  pipeline state at all.

## 2. Model and effort

The full contract is
[`references/model-routing.md`](../../plugins/dev-kit-core/references/model-routing.md). In short:

- **Each agent file sets its default** `model` and `effort` in frontmatter. Finding or moving information
  is `haiku` / `low`, clear steps are `sonnet` / `medium`, and deciding, planning or judging is
  `opus` / `medium`.
- **Phase risk adjusts the effort.** `small` lowers it one step and `high` raises it one step. Nothing goes
  above `high`. The security agents, `verifier` and `code-review-gate` are never lowered.
- **The operator wins.** A model or effort you name overrides everything, and is the only way to get
  `xhigh` or `max`.
- **Workflow scripts** take `args.routing = { agentKey: { model, effort } }`, holding only the agents that
  differ from their default. A missing entry means the agent's default.
- **Build tracks are scored.** `sprint-execution` and `bugfix-wave` tracks carry signals (novelty, logic,
  ambiguity, sensitivity, blast radius and so on) and declared `Model` and `Effort` columns. Declaring the
  signals is a judgment; turning them into a tier is a table lookup in `plugins/dk/scripts/`. The plan
  gate recomputes each track and fails one that is declared below its computed tier.

## 3. Parallel execution

Work fans out in **waves** built from **tracks**: a wave is a barrier, a track is one
independently-dispatchable unit of work inside it. Every fan-out of 2 or more units routes
through a `Workflow` script (`*.workflow.mjs`); exactly 1 unit is a plain inline `Agent`
call, because a `Workflow` for one agent is pure overhead. There is no "Workflow
unavailable, fall back to N inline calls" branch anywhere in the corpus: if a multi-unit
fan-out can't run through `Workflow`, it doesn't run degraded, it doesn't run.

**Worktree isolation is opt-in, not default.** `isolation: 'worktree'` costs real time and
disk per agent, and is reserved for the one case that actually needs it: fanned-out
members that commit **concurrently** to git and would otherwise race on the same ref or
files. Of the 23 workflow scripts in the corpus, only `sprint-execution` and `bugfix-wave`
set it — both because their tracks commit to their own branches, and in `bugfix-wave`'s
case, merge themselves back into the source branch. Every read-only or single-writer
script (`plan-review`, `discovery-map`, `review-finders`, and 18 others)
runs in the shared tree.

**The 2+/exactly-1 routing convention** is simple: unit count decides the dispatch
mechanism, not a per-caller judgment call. The one documented exception is `e2e-split`, which routes on automation *surfaces spanned*
(Playwright, Maestro) rather than unit count.

## 4. Lens-based plan review and co-location

**Lens-based plan review** is one `plan-reviewer` agent plus four lens skills
(`plan-review-eng`, `-design`, `-devex`, `-goal-backward`), dispatched N× in
parallel with one lens each. A stable agent prompt gives cache hits across the fan-out;
adding a fifth lens is a new skill file, not a new agent.

**Co-location guarantees** keep cross-referencing assets in the same plugin, so a change
to one side of a pairing can't silently drift from the other: `plan-reviewer` ships beside
its lens skills, each `dev-kit-core` command ships beside the agent it dispatches,
`writing-plans` ships beside `sprint-execution`, `gate-reverse-engineer` ships beside
`spec-miner`, and the planning references the `planner` agent reads live beside it under
`plugins/dev-kit-core/references/planning/`.

## 5. State & resumability

`/dk:run` writes three tiers, split by **how often each is read** — not by topic, because
putting them in one file makes the cheap read expensive:

| Tier | Where | Read frequency |
|---|---|---|
| Next action, loop position | `.dk-state` | Every resume |
| Progress across stages | `docs/state/STATE.md` | Stage/phase boundaries |
| Wave, gate, and round history | `docs/state/journal/<NN>-<slug>.md` | On demand only |

`.dk-state` is a **slim marker, not a journal**: a closed key set, at most 15 lines,
overwritten every step and never appended to. Its `next:` line is a pointer, not a
payload: one imperative sentence for the next action, naming a journal file when history
is actually needed rather than inlining it. On resume, the orchestrator acts on `next:`
directly instead of re-deriving position by walking `RUNBOOK.md` from scratch. Re-deriving
a mid-loop position like "round 2 of 3" from a linear spine is exactly where a resume goes
wrong. Full schema in
[`plugins/dk/references/state-contract.md`](../../plugins/dk/references/state-contract.md).
`/dk:run` commits the three files after each step, so the next one starts on a clean tree.
Driving the pipeline by hand writes none of them; `/dk:status` reports their
absence as normal, not as an error, and points back to `/dk:runbook`.

## 6. Quality machinery

- **Risk scaling.** Each phase in `ROADMAP.md` carries a `**Risk:**` line. `/dk:discover:phase`,
  `/dk:plan:review` and `/dk:plan:gate` read it through a shell `precondition:`, which skips only on a
  level it can read. A missing file or line runs the command, which then judges the level itself.
  A skipped step is recorded in the journal as a finished step.
- **Milestone options.** `docs/milestones/<M>/OPTIONS.md` holds the operator's choice of optional steps.
  A `precondition:` that reads it exits `0` on `on`, `1` on `off` and `2` when there is no answer.
  `/dk:run` runs, skips or asks on those, so an unanswered option is never skipped silently.
- **Measurement.** `dk-measure.mjs` writes one line per verified phase and reports over a milestone. With
  `graph: compare`, phases alternate with and without the code graph, so its effect shows in the numbers.
  A value that cannot be measured is `null`, never zero.
- **One home per check.** The builder runs the tests, `/dk:review:cycle` finds bugs and security
  problems in the diff, `/dk:verify:phase` checks the goal, and `/dk:final:gate` checks security across
  the milestone. The build and ship steps have no review of their own.
- **The review loop** runs at most 3 rounds, counting the first: freeze the head, fan out the
  read-only reviewers, merge their findings, one fix pass, then a re-check by the reviewers that had
  findings. Only an open P0 or P1 starts another round. A reviewer that failed to run never counts as
  clean.
- **The deterministic complexity scorer** (`complexity-score.mjs`) is the plan gate's
  check on build tracks (§2): it verifies a plan's *declared*
  `Model`/`Effort` signals against what the scorer would compute fresh, rather than trusting
  the plan's self-report, before `gate-plan-review` will pass the plan gate.
- **Guard scripts** under `scripts/checks/` (23 scripts) enforce the structural rules this
  corpus depends on but can't rely on any individual asset to remember: which commands may
  read pipeline state (`pipeline-command-guards.sh`), that a review round's frozen SHA is
  respected (`review-track-guards.sh`), that a worktree merge can't race another
  (`worktree-merge-safety-guards.sh`), and more. A guard failure is a CI-blocking signal
  that a structural invariant broke, not a style nitpick.
