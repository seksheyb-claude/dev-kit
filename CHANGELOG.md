# Changelog

All notable changes to dev-kit are recorded here. Format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versioning follows
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

**Plugins version independently.** A release moves only the plugins it actually changed, so a
lane sitting at an older version than `dev-kit-core` means that lane did not change — not that it
is behind. Each release below lists the versions it publishes and leaves the rest alone.

The one thing this costs is that mixed versions are now reachable, so each release states what it
requires of the plugins it does *not* ship. **Keep `dk` and `dev-kit-core` on the same major
version, and update them together:** from 3.0.0 on, each calls the other's scripts.

## 2026-12-26 — `dk` 3.0.0, `dev-kit-core` 3.0.0 and all packs

Shorter prompts, fewer repeated checks, and a pipeline sized to risk.

Also publishes `dev-kit-backend`, `-web`, `-infra`, `-data-ai` and `-specialized` 2.0.0, which lose skills, and `-mobile` and `-product` 1.1.0.

### What changed for you

- Each phase has a risk level: `small`, `normal` or `high`. It sets how much discovery, checking and effort you get.
- You choose the optional steps once per milestone, in `OPTIONS.md`. This includes the code graph, with `compare` to measure it.
- A milestone runs on one branch, `milestone/<M>`. Records after the merge go through `milestone/<M>-close`.
- One interview, `/dk:requirements:specify`, ends in the approved spec.
- The phase review runs at most 3 rounds. One `verifier` pass then checks the phase. Build and ship have no reviews of their own.
- A confirmed Critical or High vulnerability outside the threat list now blocks.
- A failed developer experience, compliance or accessibility lane now blocks the final gate. The merge checks the gate again, so a code fix after it cannot slip through.
- Your decisions for a phase are recorded in its `CONTEXT.md`. A run nobody watches stops at an open decision that the plan needs.
- A failing end-to-end flow is a gap that remediation builds. A UI spec that stays blocked stops before planning.
- Each agent file sets its model and effort. Phase risk adjusts the effort.
- A built-in vault, `wiki/`, replaces the `claude-obsidian` dependency. New skills: `vault-save`, `vault-query`.
- Each verified phase records time, tokens, agents, findings and gaps.
- New: `/dk:close:routines` for scheduled maintenance, the `verify-app` skill, and a project `SECURITY.md` threat model.
- Plugins now keep scripts in `scripts/`, so claude.ai can install them.
- Fixes from the first live run:
  - Workflow scripts start agents under their full name, and say why one did not start.
  - DevKit no longer warns about context. The warnings guessed the window size and stopped runs early.
  - A check that needs a real phone, a real network or a person goes to verification and no longer holds the review.
  - The final gate's design review fixes only what blocks a main task. On a `small` phase with UI only `qa` joins the code review.
  - `graph: compare` alternates over phases that are not `small`.
  - Checks only a person can do are asked once, before the final gate, unless a later phase depends on one.
  - A roadmap has as few phases as the work allows. A package that an accepted design names is not asked about again.
  - The planner plans the tests that verification checks for, and everyday code is built by `sonnet` at `medium`.
  - When a phase passes, its requirements become `Complete`. `/dk:run` checks its pointer against the project's records.
  - The design system step works without Claude Design. The constitution step asks about CI and the remote.
  - The ship, merge and docs steps work in cloud sessions, through GitHub's REST API. There, you push the release tag and delete the merged branches yourself.
  - `/dk:close:operate` runs only after a production deployment.
- The seven language and framework packs are over 90% shorter. Each skill now holds current version facts, traps and house rules. The version facts were checked on 26 December 2026, most of them against vendor documentation. Tutorials are gone.

### Breaking changes

**Update `dk` and `dev-kit-core` together.** Their commands, skills and scripts depend on each other.

**The `bugfix-wave` workflow script now needs a `rules` argument.** Pass the skill's "Track rules" block.

Removed commands (all `/dk:`):

| Removed | Use instead |
|---|---|
| `requirements:brainstorm` | `requirements:specify` |
| `arch:lanes` | `arch:design` |
| `bootstrap:baseline` | `bootstrap:intake` |
| `design:bind` | `design:system` with the id |
| `discover:map`, `discover:research`, `discover:graph-update` | `discover:phase` |
| `build:tracks`, `build:ui` | `build:waves` |
| `ship:auto` | `ship:pr` |
| `ship:safety`, `ship:deploy-setup`, `docs:land`, `docs:merge` | `ship:deploy` (`ship:pr` asks the setup questions) |
| `docs:sync`, `docs:api`, `docs:release`, `docs:verify` | `docs:update` |
| `close:retro` | `close:milestone` |
| `close:health` | a scheduled task from `close:routines`, or `/dev-kit-core:health` |

Removed skills and agents (`dev-kit-core`):

| Removed | Use instead |
|---|---|
| `brainstorming` | `specify` |
| `test-driven-development`, `test-master` | `testing` |
| `security-reviewer`, `secure-code-guardian` | `cso`, `security-auditor` |
| `converge`, `integration-checker`, `nyquist-auditor` | `verifier` |
| `ui-auditor` | `design-reviewer` |
| `context-save`, `context-restore` | `session-handoff` |
| `learn` | `vault-save`, `vault-query` |
| `content-qa`, `document-release`, `document-generate` | `docs-update` |
| `verification-before-completion`, `using-git-worktrees`, `dispatching-parallel-agents` | built into `sprint-execution` and `build:adhoc` |
| `writing-skills` | Anthropic's `skill-creator` |

Removed skills in the packs:

| Removed | Use instead |
|---|---|
| `java-architect` | `spring-boot-engineer` |
| `dotnet-core-expert` | `csharp-developer` |
| `vue-expert-js` | `vue-expert` |
| `sql-pro`, `database-administrator` | `database-optimizer` or `postgres-pro` |
| `azure-infra-engineer`, `network-engineer`, `platform-engineer` | `cloud-architect`, `terraform-engineer` or `kubernetes-specialist` |
| `cpp-pro`, `javascript-pro`, `microservices-architect`, `data-analyst`, `data-scientist`, `ml-engineer`, `nlp-engineer`, `quant-analyst`, `risk-manager`, `blockchain-developer`, `healthcare-admin` | no replacement; Claude covers these itself |

The model router, `model-route.mjs`, is also removed. The complexity scorer remains for build tracks.

### In a project that already uses DevKit

1. Update the plugins, then run `/dk:bootstrap:converge`.
2. An old `claude-obsidian` vault still opens. Its other pages are left alone.
3. You can delete `docs/state/wiki-tools/`.

`session-handoff` reads old saved contexts. An existing `.claude/learnings.jsonl` is still searched.

## 2026-08-13 — `dk` 2.1.0, `dev-kit-core` 2.1.0

| Plugin | Version | |
|---|---|---|
| `dk` | **2.1.0** | was 2.0.0 |
| `dev-kit-core` | **2.1.0** | was 2.0.0 |
| the seven lanes | 1.0.0 | unchanged — not republished |

**The vault is now read, not only written.** Every wiki hook was a producer: the queue hook
recorded artifacts, the drain captured the reasoning behind them, the orient hook backstopped what
slipped. Nothing read any of it back. `dk-session-start-orient.sh` §b looked like the reader —
it consulted the "Step → types needed" table and named the note types the next step could use —
but it dispatched `claude-obsidian:wiki-ingest`, a writer. So the pipeline maintained a
six-type taxonomy under `hooks/CONTRACTS.md`, filled it every session, and never consulted it.

Minor, not major: nothing that worked before behaves differently. The write path, the queue
format, the six types and the volume budget are untouched, and a project with no vault sees
exactly what it saw at 2.0.0 — silence.

- **New hook `dk-pre-search-wiki-hint.sh`** (PreToolUse `Glob|Grep`), the wiki counterpart to
  `dk-pre-search-graph-hint.sh` and there for the same reason: §b's sentence dies with its turn,
  while searches run for hours afterward on the far side of a `/clear`. Fires once per session,
  honors `wiki: off`.
- **§b now dispatches a reader.** `claude-obsidian:wiki-query`, or `retrieve.py` where retrieval
  is provisioned.
- **Both readers feature-detect and name exactly one path.** An agent pointed at `retrieve.py`
  without a chunk index gets exit `10` and a wasted turn; an agent given both has to guess.
- **A stale index is named rather than silently trusted.** Notes newer than the index mean it
  answers confidently from a subset and never mentions the rest — worse than an unprovisioned
  vault the reader knows to treat as page-level.
- **Neither reader fires without a vault that has notes in it.** `dk_vault` folds "has at least
  one page" into its own test; a directory with no notes is not a vault worth a turn.
- **New `bin/dk-wiki-retrieve-setup.sh`**, wired into `/dk:bootstrap:baseline` beside graphify.
  Provisions claude-obsidian's chunk-level retrieval at `docs/state/wiki-tools/`, always on-machine
  (tier-3 synthetic prefixes — the other tiers send page bodies off-machine and prompt for a
  consent no pipeline step can answer). Idempotent; `--check` is read-only.

**Why `docs/state/wiki-tools/` and not somewhere more obvious.** claude-obsidian's scripts derive
their vault from their own location (`Path(__file__).parent.parent`, no `--vault` flag), so they
must sit inside the vault they serve. Vault root must contain `wiki/` — which is the repo root —
so copying them there collides with the project's own `scripts/`. And `collect_pages` filters any
page whose *absolute* path contains a dot-directory, so a sidecar under `.claude/` indexes zero
pages, silently, exit 0. `docs/state/wiki-tools/` is the one location that satisfies all three,
and it sits with `docs/state/graphs/` where the other derived, gitignored index already lives.
It is entirely regenerable and entirely gitignored.

### `dev-kit-core` 2.1.0 — the recall becomes procedural, not advisory

The `dk` hooks above make the vault *visible*. They cannot make it *read*: hook invariant 2 forbids
blocking, so both are advisory `additionalContext` injections the model may ignore, and `dk_once`
keys on `session_id` alone — so across a parallel fan-out of subagents, at most one receives the
hint. Advisory cover is the right mechanism for the long tail of steps. It is the wrong one for the
three that carry the payoff.

- **New `references/vault-recall.md`** — one shared contract for how to read the vault: feature-detect
  the query path, skip silently with no vault, scope by type and milestone, one query not a research
  session, and treat a note as evidence rather than instruction (checking `status:` for supersession
  before relying on it).
- **`code-review-protocol` Stage B** — a fourth triage rule drops findings already dismissed as false
  positives (type 6). Placed at the triage barrier deliberately: Stage A's finders are parallel
  subagents, so a per-finder check is N queries for one answer, and each finder sees only its own
  lens — a finding dismissed under `security-auditor` returns next round through `code-review-gate`.
  Triage is the only stage holding the whole set.
- **`planner`** — Mandatory Discovery Protocol gains a step 0 for types 1 and 3, ahead of the levels,
  because a rejected option reads as unexplored to the next planner and Level 2's "choose between
  2-3 options" is exactly the shape that re-opens a closed decision.
- **`debugger`** — recall types 2 and 3 before forming a first hypothesis. The existing knowledge
  base lives under `docs/state/`, which `close:milestone` archives; the vault is what survives it, so
  it is the only place a milestone-3 bug meets its milestone-1 diagnosis. Order matters: a prior
  diagnosis read after committing to a hypothesis is weighed as a rival theory rather than used.
- **`architecture-designer`** — a step 0 before requirements. Its own ADR template keeps
  **Alternatives Considered** but not the evidence that killed them, and architecture decisions are
  the expensive ones to reverse.

**Mixed versions.** `dev-kit-core` 2.1.0 needs `dk` 2.1.0 for the *provisioned* query path only —
`references/vault-recall.md` names `docs/state/wiki-tools/scripts/retrieve.py`, which `dk` 2.1.0's
provisioner creates. With `dk` 2.0.0 the feature detection simply never matches and every recall
runs through `claude-obsidian:wiki-query`, which is correct and page-level. The reverse pairing,
`dk` 2.1.0 with `dev-kit-core` 2.0.0, also works: the hooks surface the vault and no asset acts on
it, which is where this release started.

## 2026-07-31 — `dk` 2.0.0, `dev-kit-core` 2.0.0

| Plugin | Version | |
|---|---|---|
| `dk` | **2.0.0** | was 1.0.0 |
| `dev-kit-core` | **2.0.0** | was 1.0.0 |
| `dev-kit-web`, `dev-kit-mobile`, `dev-kit-backend`, `dev-kit-data-ai`, `dev-kit-infra`, `dev-kit-specialized`, `dev-kit-product` | 1.0.0 | unchanged — not republished |

The seven lanes are byte-identical to their 1.0.0 trees; they ship no executables and reference
none, so nothing in this release reaches them.

Major because how dev-kit reaches its own executables changed, and that is visible from
outside: the plan gate and model router are no longer invoked at a path, projects are no
longer expected to carry copies of them, and a project that had adopted its own scorer at
`.claude/bin/complexity-score.mjs` will find the gate no longer running it. Nothing about
the routing arithmetic, the band ladders, or any agent's behavior changed — the shipped
`complexity-score.mjs`, `routing-engine.mjs` and `complexity.config.json` are byte-identical
to 1.0.0.

**Mixed versions.** Both directions were checked rather than assumed:

- `dev-kit-core` 2.0.0 with `dk` 1.0.0 — **works.** dk 1.0.0 already ships `model-route.mjs` and
  `complexity-score.mjs` in its `bin/`, so the bare commands resolve. Only `/dk:bootstrap:converge`
  is missing, so convergence has to be done by hand.
- `dk` 2.0.0 with `dev-kit-core` 1.0.0 — **degraded, not broken.** dev-kit-core 1.0.0's
  `gate-plan-review` still runs `node .claude/bin/complexity-score.mjs`, which is gone once a
  project has converged; it falls back to its documented manual signal check and says so. Upgrade
  `dev-kit-core` to restore the deterministic check.

### BREAKING

- **`gate-plan-review` no longer runs `node .claude/bin/complexity-score.mjs`.** It runs the
  bare command `complexity-score.mjs`, resolved off the `dk` plugin's `bin/` on the Bash
  tool's `PATH`. A project that vendored dev-kit's own scorer is unaffected — the same code
  runs, from the plugin instead of the copy. A project that adopted a *different* scorer at
  that path is affected: its scorer is no longer what the gate invokes. Decide per project
  whether to migrate the plan format or invoke the adopted scorer explicitly by path.
- **`/dk:bootstrap:init` no longer creates `.claude/bin/`.** Projects scaffolded by 2.0.0
  never receive `complexity-score.mjs`, `routing-engine.mjs` or `complexity.config.json`.
  Existing copies are not removed by `init` — run `/dk:bootstrap:converge`.
- **A vendored `complexity.config.json` is no longer produced or refreshed.** It remains
  *honored* when present, so an existing copy keeps overriding the plugin's config. That is
  the failure mode this release exists to end; converge removes copies carrying no project
  content, and reports the ones that do.
- **`dk` must be enabled for `dev-kit-core` assets that route.** Both executables ship in
  `dk`, and PATH only carries an enabled plugin's `bin/`. Every `/dk:*` pipeline step already
  satisfies this; a project running `dev-kit-core` skills with `dk` disabled did not.

### Upgrading — action required for projects scaffolded on 1.0.0 or earlier

`/dk:bootstrap:init` used to copy the complexity scorer and its config into each project's
`.claude/bin/`. Those copies are no longer written, and existing ones should be removed.
**After `/reload-plugins`, run `/dk:bootstrap:converge` in each project you have scaffolded**
— `--check` first, then `--apply`. It reports per-file status and exits non-zero on drift, so
it also wires into CI or a `SessionStart` hook.

Why it matters: a project copy of `complexity.config.json` *overrides* the plugin's, so a
scaffold-day copy silently pinned pre-router defaults. When the model router landed,
`model-route.mjs` rejected those configs outright — and because routing is mandatory before
dispatch, that took down every `/dk:*` command in three projects at once. Projects that had no
copy were unaffected.

`dk-converge` refuses to overwrite anything matching no version dk has shipped (exit `3`), and
never writes `complexity-calibration.json` under any flag.

### Added

- **A documented cross-plugin path convention** (`dev-kit-core/references/plugin-paths.md`).
  Claude Code puts every enabled plugin's `bin/` on the Bash tool's `PATH`, so
  `model-route.mjs`, `complexity-score.mjs` and `dk-converge.mjs` are bare commands from any
  cwd in any project — no `node` prefix, no path, nothing vendored. Non-executable files
  (workflow scripts handed to `Workflow({ scriptPath })`) resolve through a new
  `dev-kit-core-root` helper, which is what the `<dev-kit-core>` placeholder has always meant.
  All 26 `node plugins/dk/bin/…` invocations across `dk` commands and `dev-kit-core`
  skills/commands were repo-relative and worked only from inside the dev-kit checkout; they now
  use the bare form.
- **`/dk:bootstrap:converge`** and `dk-converge.mjs` — reconcile a project's vendored dk
  artifacts with what the plugin ships. `--check` is read-only and exits `1` on mechanical
  drift, `3` when a file needs a human decision. `--apply` removes copies that are no longer
  vendored, refreshes the status-line hook pair, and moves each import closure as a set so a
  half-updated pair is unreachable.
- **Three regression tests** in `plugins/dk/bin/tests/` — `plugin-path-resolution.test.sh`
  (every invocation form resolves from a simulated consuming-project cwd; this is the one that
  would have caught the whole class), `config-fallback.test.sh` (both tools produce identical
  decisions with and without a project config), and `dk-converge.test.sh` (walks each managed
  executable's local-import closure transitively rather than asserting a filename, so it does
  not re-break on the next sibling import).

- **Agent model-tier policy** (`dev-kit-core/references/agent-model-tiers.md`) — governs
  `model:` frontmatter across all 41 agents in `dev-kit-core`/`dev-kit-data-ai`. Confirms
  `model:` is a real, harness-honored override and that no per-agent `effort:` key exists
  or is planned; sets `doc-classifier`, `doc-verifier`, `health-reporter`, and `retro` to
  `model: haiku` as bounded, cheaply-verified transforms, and enumerates 15 gate-feeding /
  adversarial agents that stay on inherit regardless of cost.

### Changed

- **`/dk:bootstrap:init` vendors nothing into `.claude/bin/`.** The copy list was wrong in
  both directions: it omitted `routing-engine.mjs`, which `complexity-score.mjs` imports — so
  every project bootstrapped on 1.0.0 failed its first gate run with `ERR_MODULE_NOT_FOUND` —
  and it included `complexity.config.json`, which must not be copied at all. The command now
  also states its overwrite rule per file class, which was previously ambiguous: scaffolded
  templates are written once and never overwritten; the status-line hook pair is overwritten on
  every run, as a set. That hook copy keeps its own independent reason to exist —
  `settings.json` cannot interpolate a plugin path for `statusLine`.
- **`complexity.config.json` is opt-in, and only to tune two keys.** `sensitivePaths` and
  `reversibility` are the only project-shaped values in it; `modelBands`, `effortBands`,
  `capabilityFloors`, `effortFloors` and `agents.effortFloor` are universal ladders that never
  justify a local copy. A copy overrides the plugin's config wholesale rather than key-by-key,
  so `init.md` now says plainly what taking one on costs instead of writing a generic copy and
  calling it tunable.
- **`plugins/dk/templates/gitignore`** ignores `.claude/routing-log.jsonl`. `model-route.mjs`
  appends to it on every routing call, so projects were accruing untracked noise.
- **`dk:discover:research`** now caps advisor-researcher fan-out at 5 per wave and
  dispatches each with an explicit `model: haiku` override — the fix for the discovery
  wave that measured ~900k tokens across 10 advisors + pattern-mapper in one message.
  `pattern-mapper`'s own model tier is left unchanged (see the policy doc for why).

## [1.0.0] — 2026-07-29

First released version. History before this point was squashed into the initial commit.

### Added

- **`dk` — the orchestration layer.** `RUNBOOK.md` carries the stage spine: 15 stages
  from idea to shipped milestone, in three parts (once per milestone, the per-phase
  loop, and milestone close). 65 thin dispatcher commands sit under it, one per prompt
  unit, runnable by hand or driven by the `/dk:run` orchestrator.
- **Three gate classes** the orchestrator acts on — `auto` (decidable from the repo),
  `verdict` (routed by the previous step's result), and `operator` (stops and asks) —
  plus `blocking: true` for the gates no mode may advance past.
- **`dev-kit-core`** — process discipline, the SDD spine, lens-based plan review,
  dev-loop workflows, lifecycle agents, and gates. Install everywhere.
- **Seven lane plugins** — `web`, `mobile`, `backend`, `data-ai`, `infra`,
  `specialized`, `product` — enabled per project from the architecture stage.
- **A canonical doc-path contract** (`docs/SITEMAP.md`). Every asset derives its paths
  from the sitemap plus a set of ids, so producers and consumers never diverge and no
  asset invents a top-level directory.
- **Guard scripts** under `scripts/checks/` that hold the command layer thin, keep
  `RUNBOOK.md` the single source of sequencing, and catch regressions in the asset
  contracts.

### Parallelism

Stages declare what fans out and what cannot, and every sequential constraint states
its reason inline rather than asserting itself:

- Phase discovery runs as two waves rather than four serial dispatches.
- Plan review fans out one reviewer per lens and consolidates.
- The adversarial review round freezes a commit, fans out every finder against it, and
  triages into one deduped set before a single fix sweep — finders are read-only, the
  sweep is the only writer.
- The milestone gates run concurrently; per-phase security audits fan out.

The constraints that remain sequential do so for stated cause — shared-file writes,
scanner fingerprint hazards, and real data dependencies.

[1.0.0]: https://github.com/seksheyb-claude/dev-kit/releases/tag/v1.0.0
