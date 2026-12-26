# DevKit refresh plan — December 2026

**Status:** approved 2026-12-26. Run 1 done. Run 2 wave 1 merged (plan and build, review, verify, scaling). Run 2 done, including 17 hand-off fixes from an independent walk-through and working reference paths. Run 3, the packs and the fixes from the first live run are merged. The pull request merge works on GitHub. Next: release 3.0.0, check the install from claude.ai, then a real milestone, which will be the first run of a `high` phase.

**Run 1 notes:** added a track that moves both `bin/` folders to `scripts/`, because claude.ai refuses plugins with a top-level `bin/`. Still to do: one live test in a cloud session; version numbers and changelog at release; wire `verify-app` into the pipeline (3B); `operator-effort` in the planner's signal block and an effort ceiling in the `gate-plan-review` fallback (3A, 4C); reconcile the template sitemap with `docs/SITEMAP.md` (4C).
**Goal:** shorter prompts, fewer repeated checks, and a DevKit that works alone, including in the cloud.
**How it runs:** three `bugfix-wave` runs on one branch. A track owns its files; no two tracks in a wave edit the same file.

## Rules for every track

1. Keep what Claude cannot know: file paths, gate rules, verdict names, schemas, past decisions, known traps.
2. Remove capitals for emphasis, excuse tables, repeated reminders, "be thorough", and generic engineering advice.
3. State the outcome and the check. Give steps only where the order matters.
4. Keep script inputs, JSON fields and verdict words unchanged unless the track says otherwise.
5. If a guard script pins wording that we remove, update the guard to test the behaviour. Never delete a guard to get a pass.
6. Done means: all scripts in `scripts/checks/`, `plugins/dk/bin/tests/` and `plugins/dk/hooks/tests/` pass, and `claude plugin validate .` passes.

**Baseline on 2026-12-26:** 15 of 16 test scripts pass (the wiki setup test needs `claude-obsidian`). 20 of 22 guard scripts pass; `prd-retirement-guards.sh` and `orphan-asset-guards.sh` already fail on `main`.

---

## Run 1 — fix and add

### Wave 1

| Track | Work | Files owned | Model / effort |
|---|---|---|---|
| 1A hooks | Fire the graph and wiki hints on `Bash` searches (`grep`, `rg`, `find`) as well as `Glob` and `Grep`. Keep once per session. Fix the three retired-PRD lines that fail the guard. | `plugins/dk/hooks/**` | Sonnet / medium |
| 1B router | Send effort as a real Agent parameter (needs Claude Code 2.1.292+; keep the text fallback for older versions). Default medium. Ceiling high. `xhigh` and `max` only when the operator names them. Remove the blanket high floor on 15 agents; keep high for `security-auditor` and `penetration-tester`. | `plugins/dk/bin/routing-engine.mjs`, `model-route.mjs`, `complexity-score.mjs`, `complexity.config.json`, their tests; `references/model-routing.md`, `agent-model-tiers.md`, `complexity-signals.md` | Sonnet / high |
| 1C names | Replace the old repo name with `seksheyb-claude/dev-kit`. Pipeline files keep the aliases `opus`, `sonnet`, `haiku`. API code samples need a full model ID, because an alias does not work there: update those six lines. | `README.md`, `docs/guide/getting-started.md`, all `plugin.json`, `templates/settings.json`, `templates/SITEMAP.provenance`, `dev-kit-data-ai` samples | Haiku / low |
| 1D guard | `orphan-asset-guards.sh` wrongly reports 33 `dk` slash commands as unused files, plus `workflows/CONVERSIONS.md`. Teach it that a command is an entry point, then decide on `CONVERSIONS.md`. | `scripts/checks/orphan-asset-guards.sh`, `references/workflows/CONVERSIONS.md` | Sonnet / low |

### Wave 2 (needs wave 1)

| Track | Work | Files owned | Model / effort |
|---|---|---|---|
| 2A vault | Build the vault into DevKit. See "Vault design". | new `dev-kit-core/skills/vault-*`, `references/vault-recall.md`, `plugins/dk/hooks/**`, `bin/dk-wiki-retrieve-setup.sh` and its test, `commands/bootstrap/baseline.md` | Opus / medium |
| 2B context | Add `PRODUCT.md`, project `SECURITY.md` and the `verify` skill. See "Product, security and verify". | both `SITEMAP.md` copies, `references/doc-sitemap.md`, `templates/CLAUDE.md.template`, `skills/constitution/**`, `skills/cso/**`, `agents/security-auditor.md`, `commands/bootstrap/{init,constitution}.md` | Sonnet / medium |
| 2C routines | Add routine prompts and a command that sets them up. See "Routines". | new `plugins/dk/routines/*.md`, new `commands/close/routines.md` | Sonnet / medium |

---

## Run 2 — shorten the loop, then trim a sample

### Wave 1

| Track | Work | Files owned | Model / effort |
|---|---|---|---|
| 3A plan and build | Goal-style plans; no reviews inside the build; the `/batch` pattern for large mechanical changes | `agents/planner.md`, `skills/{writing-plans,sprint-execution}`, `references/planning/**`, `sprint-execution.workflow.mjs`, `commands/plan/write.md`, `commands/build/**` | Opus / medium |
| 3B review | The review rules in the contract | `skills/code-review-protocol/**`, `agents/code-review-gate.md`, `review-finders.workflow.mjs`, `commands/review/**` | Opus / medium |
| 3C verify | One verification pass; remove three assets | `agents/verifier.md`, the removed assets, `verify-phase.workflow.mjs`, `commands/verify/**`, `skills/analyze` references | Opus / medium |
| 3D scaling | Risk levels through the pipeline | `RUNBOOK.md`, `commands/run.md`, `commands/{discover,final,ship}/**`, `commands/plan/{review,gate}.md`, `agents/roadmapper.md`, their workflows, `docs/guide/**` | Opus / medium |

**Risk scaling**

| Phase | Discovery | Plan check | Review |
|---|---|---|---|
| Small: few files, no sensitive path | none | none | one review at medium |
| Normal | one mapper, one researcher | plan gate | one review, one re-check |
| High: auth, payments, data migration, new architecture | full discovery | plan gate plus engineering lens | review plus security, up to 3 rounds |

The scope, architecture and final security gates stay blocking at every level.

### Wave 2

| Track | Work | Model / effort |
|---|---|---|
| 3E sample trim | Trim three files as the pattern: `brainstorming`, `test-driven-development`, `phase-researcher`. | Opus / medium |

**Checkpoint: you review the sample before run 3.**

---

## Run 2 contract

Every run 2 track builds to these rules, so that the parts fit without waiting for each other.

**Phase risk**
- Values: `small`, `normal`, `high`. The roadmapper writes one line in each phase entry of `ROADMAP.md`: `**Risk:** normal — <reason>`. The operator can change it.
- `high`: authentication, payments, data migration, secrets, new architecture, or anything hard to undo. `small`: a few files, no sensitive path, easy to undo. Everything else is `normal`.
- A command that needs the level reads that line. If it is missing, the command judges it, says so in one line and carries on.
- A diff that touches a path in `sensitivePaths.critical` is reviewed as `high`, whatever the line says. No step lowers the level.

**Who checks what.** Each check has one home.

| Check | Home |
|---|---|
| Tests pass on the task and after each merge | the builder, then the build orchestrator (step 8) |
| Bugs and security in the diff | the review (step 10) |
| The goal is met, parts connect, requirements have tests, the running app works | the verification pass (step 11) |
| Security across the milestone | the final gate (step 12) |

The build step has no review agents of its own, and the ship step does not review again.

**Review (step 10)**
- Round 1 reviewers: `code-review-gate` always; `ui-auditor` and `qa` in report-only mode when the phase shipped UI; `security-auditor` when risk is `high`. `verifier` is not a reviewer.
- Then one fix pass over the merged findings, then one re-check of the fixes and the code they touch, by the reviewers that had findings.
- P0 and P1 still open after the re-check start another fix and re-check. P2 is fixed in the pass but does not start a round. P3, P4 and bugs that were there before the change are listed, not fixed.
- The limit is 3 rounds, counting the first review as round 1. Open P0 or P1 after round 3 stops the pipeline and asks the operator.
- A reviewer that failed to run, or a check it could not finish, is never counted as clean.
- A root `REVIEW.md` holds project review rules, when the project has one.

**Verification (step 11)**
- One agent, `verifier`, does the whole pass. It takes over the useful checks of `converge`, `integration-checker` and `nyquist-auditor`, which are removed.
- It is read-only on source and tests. It uses `verify-app` when the phase changed behaviour a user or caller can see.
- Verdicts stay `passed`, `gaps_found`, `human_needed`. Each gap is written so that a builder can act on it: what is missing, where, which requirement, and how to tell it is done. Missing tests are gaps.
- `eval-auditor` runs beside it only when the phase has an AI eval contract.
- `gaps_found` goes to `verify:remediate`, which builds the gaps and verifies again. The same gap surviving two cycles goes to the operator.

**Plans**
- A plan states, for each piece of work: goal, scope and what not to touch, evidence, done when, and ask first. Exact steps only where the order matters or the action is hard to undo.
- Plan size follows the work. No context percentages and no fixed task count. Waves and file ownership stay.
- `<task>` blocks, the Parallel Execution Map, the signal block columns and file names keep their current form, because scripts read them.

---

## Run 2, wave 2 contract — step cuts

**Final step commands (37).** Removed names have no alias left behind.

| Group | Commands | Absorbs |
|---|---|---|
| bootstrap | `init`, `constitution`, `intake`, `converge` | `baseline` goes into `intake` |
| requirements | `specify`, `market`, `premortem`, `scope-gate` | `brainstorm` goes into `specify` |
| arch | `design`, `gate` | `lanes` goes into `design` |
| roadmap | `build` | |
| design | `system` | `bind` |
| discover | `phase` | `map`, `research`, `graph-update` |
| spec | `phase` | |
| plan | `write`, `review`, `gate` | |
| build | `waves`, `adhoc` | `tracks`, `ui` |
| debug | `run` | |
| review | `cycle`, `once` | |
| verify | `phase`, `human`, `remediate`, `e2e` | |
| final | `gate` | |
| ship | `pr`, `infra`, `deploy` | `auto` goes into `pr`; `safety`, `deploy-setup`, `docs:land`, `docs:merge` go into `deploy` |
| docs | `update` | `sync`, `api`, `release`, `verify` |
| close | `operate`, `product-loop`, `incident`, `followups`, `routines`, `milestone` | `retro` goes into `milestone`; `health` becomes a routine |

Order at the end: `ship:infra` (if needed), `ship:pr`, `docs:update` on the open PR, `ship:deploy`, then close.

**Milestone options.** The operator is asked once, at the start of a milestone, in `bootstrap:constitution`. The answers go in `docs/milestones/<M>/OPTIONS.md`:

```
market: on | off
premortem: on | off
product-loop: on | off
followups: on | off
graph: on | off | compare
```

The matching commands read that file. If the file or the line is missing, the command asks, as it does today. An operator who types a command by hand always gets it. `build:adhoc` needs no option; it runs when there are such tasks.

**Sized by need**
- `intake` runs only for a repo with existing code or documents. The full `cso` audit runs once per repo, not every milestone.
- `roadmap:build` runs the four-axis research only for a new product, a new domain or an unproven technology. Otherwise the roadmapper works alone.
- `discover:phase`: `small` skips it. `normal` runs the phase-researcher when the phase needs outside knowledge, such as a new library or API. `high` adds the mappers, the assumptions-analyzer, the pattern-mapper and one advisor per open decision. The mappers also run at `normal` when the repo is large and this part has not been mapped.

**Model and effort**
- Each agent file sets its default `model` and `effort` in frontmatter, from the operator's table: finding or moving information is `haiku` / `low`; clear steps are `sonnet` / `medium`; deciding, planning and judging are `opus` / `medium`.
- `references/model-routing.md` holds one short table that adjusts the defaults by phase risk. `small` lowers effort one step, `high` raises it one step. Nothing goes above `high`. The security agents, `verifier` and `code-review-gate` are never lowered.
- An operator's named model or effort wins over everything.
- Commands and skills replace the "Model routing (mandatory, before dispatch)" paragraph with one line: `Model and effort: agent defaults, adjusted for this phase's risk per references/model-routing.md.` Workflow scripts keep `args.routing`; the caller passes only the agents that differ from their default.
- Build tracks keep the scorer and the signal block.

**Measurement**
- `dk-measure.mjs` in `plugins/dk/scripts/` records one line per phase in `docs/state/baselines/phase-metrics.jsonl`. `dk-measure.mjs phase <M> <NN>` runs at the end of `verify:phase` when the verdict is `passed`; `dk-measure.mjs report <M>` runs in `close:milestone`.
- It records elapsed time, tokens, agents started, P0 and P1 found by review, gaps found by verification, files opened before the first edit, risk, and whether the graph was on.
- `dk-measure.mjs graph <M> <NN>` prints `on` or `off` for a phase, from `OPTIONS.md`. `compare` alternates phases. The graph steps and the search hint follow it.
- A value that cannot be measured is written as `null`, never as zero.

---

## Run 3 — trim everything else

**Lessons from the sample trim**
- Pattern files: `skills/testing`, `agents/phase-researcher.md`, `skills/systematic-debugging` with `agents/debugger.md`.
- List what other files read from an asset before cutting it. Keep those names exactly, or change both sides.
- An agent that always needs a skill lists it in `skills:`. File paths follow `references/plugin-paths.md`.
- Run every command that a prompt tells Claude to run. Two in the old files could not work.

Scope: every skill and agent over 1,000 words. At baseline that is 47 files over 1,500 words and 22 files from 1,000 to 1,500. Files already rewritten in runs 1 and 2 get a check only.

**Target:** 1,500 words or fewer in the main file. Move rarely used detail to `references/`. A file may stay longer if the track says why.

| Track | Files | Model / effort |
|---|---|---|
| 4A research and roadmap | roadmapper, project-researcher, codebase-mapper, pattern-mapper, doc agents, domain-researcher, research-synthesizer, assumption-mapping, backlog-grooming | Sonnet / medium |
| 4B design and UI | design-consultation, design-reviewer, design-html, ui-auditor, ui-researcher, ui-checker, plan-review-design | Sonnet / medium |
| 4C gates and specs | gate-plan-review, gate-automation, plan-reviewer, plan-review-eng / devex / goal-backward, spec-review-cpo, sdd-review-cto, specify, analyze, constitution, devex-review | Opus / medium |
| 4D ship and docs | ship, land-and-deploy, document-release, document-generate, finishing-a-development-branch, code-documenter, diagram | Sonnet / medium |
| 4E fix and test | debugger, systematic-debugging, qa, security-auditor, cso, bugfix-wave, verification-before-completion, using-git-worktrees, dispatching-parallel-agents | Sonnet / medium |
| 4F tools and lanes | graphify, writing-skills, architecture-designer, and the lane files over 1,000 words | Sonnet / medium |

Then, in the main thread: one `/code-review medium` of the branch, versions, `CHANGELOG.md`, `known-versions.json` hashes, and `docs/catalog`.

---

## Vault design

**Decided:** a lightweight vault built into DevKit, on by default. Its main job is to **capture** the reasoning that is lost when a session ends.

- **Scaffolded:** `/dk:bootstrap:init` creates `wiki/`. In an existing DevKit project, the first save creates it. Nothing else to install.
- **Fixed contract:** the rules ship with the plugin and are the same in every repo. No contract to compile or approve per project. The six note types, `type` / `scope` / `status`, and the 10–20 notes per milestone stay as they are.
- **Capture:** the existing hooks notice a decision, post-mortem, constraint, research result, retrospect or dismissed finding. They then ask Claude to save the reasoning while it is still in context.
- **Two skills:** `vault-save` writes one note (what was decided, what lost and why, link to the source file). `vault-query` finds notes by type, scope and words, and cites them.
- **One script:** checks required fields, links and replaced decisions. It runs on save and at milestone close.
- **Removed:** the `claude-obsidian` dependency and its search index. Our own code only.
- **Off switch:** `wiki: off` in `.dk-state` still works.
- Notes stay plain Markdown, so Obsidian can open the folder.

## Product, security and verify

| Boris's file | What DevKit has today | Gap | Change |
|---|---|---|---|
| `PRODUCT.md` | `PROJECT.md` (what, why, for whom) and `constitution.md` (principles) | Agents read `PROJECT.md`, but no command clearly creates it. No product-behaviour principles. | Extend `PROJECT.md` with a "Product principles" section and create it at bootstrap. No new file. |
| `DESIGN.md` | `docs/global/design/DESIGN.md` | None | Keep |
| `SECURITY.md` | A per-phase audit report and a threat table in each plan | No project-level statement of users, assets, attackers and accepted risks | Add `docs/global/project/SECURITY.md`, one page, four questions. `cso`, `security-auditor` and the planner read it. |

`verify` skill: bootstrap creates `.claude/skills/verify/SKILL.md` in each project. It starts the real app, uses it as a person would, tries to break the change, and reports what it saw. Step 11 and the ship step call it.

## What we take from the built-in tools

| Tool | We add to DevKit |
|---|---|
| `/code-review` | An effort level per review. Findings split into important, pre-existing and nit, with the last two hidden by default. Project rules in a root `REVIEW.md`. |
| `/verify` | Run the real app, not only tests. Save the working launch steps for next time. Run before each commit that changes behaviour. |
| `/batch` | For one large mechanical change: split into 5–30 units, approve the plan once, then one worktree and one test run per unit. |

The built-in prompts are not published as files. We build from their documentation, in our own words.

## Where DevKit has too much

**Decision needed (D2).** Recommended merges, done in run 3:

| Overlap | Recommendation |
|---|---|
| `verifier`, `converge`, `integration-checker`, `nyquist-auditor` | One verification pass (run 2) |
| `security-reviewer`, `secure-code-guardian`, `cso`, `security-auditor` | Keep `cso` and `security-auditor`; fold in the rest |
| `test-driven-development`, `test-master` | One testing skill |
| `design-reviewer`, `ui-auditor` | One live design review |
| `context-save`, `context-restore`, `learn`, `STATE.md`, the vault | Keep `STATE.md` for position and the vault for lasting knowledge; fold in the rest |
| `verification-before-completion`, `using-git-worktrees`, `dispatching-parallel-agents` | Claude Code does most of this now. Reduce to a few lines inside the skills that call them |
| `writing-skills` | Retire; use Anthropic's `skill-creator` |
| Three copies of `bugfix-wave` (7,280 words here, 2,814 in utility-skills, 1,437 alone) | Make the DevKit copy the only source |

## Goal-style briefs

Today a plan lists each step. A goal-style brief gives the target and lets Claude choose the steps.

```
Goal: customers can cancel a booking from the site.
Scope: booking page and API. Do not touch payments.
Evidence: SPEC.md section 3; the existing refund flow.
Done when: the cancel tests pass, /verify shows the bed free again, and a double click cancels once.
Ask me first: any database migration.
```

Exact steps stay for risky work, such as migrations and deploys.

## Routines

A routine is a saved prompt that runs in the cloud on a schedule, on a fresh copy of the repo, and opens a pull request. Your laptop can be off.

| Routine | When | Result |
|---|---|---|
| Sonar check | weekly | Reads quality gate, new issues, duplication and debt. Writes a trend report. Fixes up to 5 clear issues in one PR. |
| Dead code | monthly | One PR per removal, with proof that it is unused |
| Flaky tests | weekly | Root-cause fixes from CI history |
| Docs drift | weekly | Fixes docs that the week's code made wrong |

**Sonar rules:** the server is self-hosted on the operator's own cloud. The routine reads it through Sonar's Web API, using a server address and a token, so it needs no Docker and also works with SonarQube Cloud. The project must already be scanned. The cloud environment must be able to reach the server, and the token is stored as a network secret, never in the repo. The routine never closes or re-marks an issue in Sonar.

Each routine is created in your account only after your yes. Runs count towards your plan.

## Cloud support

| Fact | Effect on DevKit |
|---|---|
| Hosted cloud sessions do not add marketplaces listed in a repo's settings | The scaffolded `settings.json` does not turn DevKit on in the cloud. Add DevKit to your claude.ai account under Customize > Plugins. |
| Plugins on your account load in cloud threads, and a loaded plugin's hooks register automatically | DevKit's plugin hooks should run there. This is from the docs; it still needs one live test. |
| Project threads skip hooks in the repo's own `.claude/settings.json` | Keep every essential hook in the plugin, not in the project |

**Live test after run 1:** add DevKit to your account, start a new cloud session on a scaffolded project, and check that the session-start message appears.

## Decisions

| # | Question | Decision |
|---|---|---|
| D1 | Which vault? | Lightweight, built in, scaffolded and on by default, focused on capture |
| D2 | Merge what is excessive? | Yes, all |
| D3 | Which Sonar? | Self-hosted on the operator's own cloud |

## Sources

Boris Cherny's 23 December 2026 thread, read through howborisusesclaudecode.com and news.sulat.com, not on X. Anthropic docs: Claude Code best practices, tools reference, subagents, projects, cloud environments, plugin components, commands, local code review, scheduled tasks; prompting guides for Opus 5, 5.5 and 5.6. SonarSource docs: Claude Code plugin and MCP server. The risk levels, round limits and merges are our judgment, not Anthropic's instructions.
