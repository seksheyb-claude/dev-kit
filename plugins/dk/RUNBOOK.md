# RUNBOOK: idea → shipped milestone, stage by stage

The ordered stage list for a dev-kit milestone. Type the commands yourself, or let `/dk:run` walk it.

This file and the `dk` commands carry only what no asset can know: which asset to invoke, ids (never
paths), mode, gates, order, session boundaries and scope narrowing. Methodology, templates and paths
belong in the asset. Enforced by `scripts/checks/pipeline-command-guards.sh`.

**Session boundary** means `context-save`, then `/clear`; the next step opens with
`context-restore`. There are two: after step 2, because new lane plugins load in a new session, and
at the end of each phase, because a fresh view plans the next one from what is on disk. Compaction
handles the rest. `--manual` and `--auto` stop there; `--sleep` writes state and continues.

## The three gate classes

| Class | Frontmatter | Manual | Auto | Sleep |
|---|---|---|---|---|
| **A** — decidable from the repo | `gate: auto` + `precondition:` | you decide | predicate decides | predicate decides |
| **B** — decided by the previous verdict | `gate: verdict` + `on:` | you decide | routes on verdict | routes on verdict |
| **C** — operator judgment | `gate: operator` + `asks:` | you decide | **stops, asks you** | policy answers, or hard stop |
| — unconditional | `gate: always` | you run it | runs | runs |

`blocking: true` means a bad verdict stops the pipeline — no mode may advance past it.

## Phase risk

The roadmapper writes `**Risk:** <level> — <reason>` in each phase entry; you can change it. A command
that finds no line judges the level and says so.

- `high`: authentication, payments, data migration, secrets, new architecture, or hard to undo.
- `small`: a few files, no sensitive path, easy to undo.
- `normal`: everything else.

| Step | `small` | `normal` | `high` |
|---|---|---|---|
| 5 Discovery | skipped | one mapper, one researcher | the full set, both waves |
| 7 Plan checks | none | the plan gate | the plan gate plus the engineering lens |
| 10 Review | one review | one review, one re-check | review plus security, up to 3 rounds |

A diff on a critical sensitive path is reviewed as `high` whatever the line says. No step lowers a
level. The scope, architecture and final gates block at every level.

---

# Part A — once per milestone

## 0. Bootstrap
`/dk:bootstrap:init myProject` — or `--here` to adopt an existing repo. Then start a session in it.

*(after any `dk` plugin update, in each project you have already scaffolded)* —
`/dk:bootstrap:converge`: a stale vendored copy overrides the plugin's own. Exit `3` means a file
needs your decision.

`/dk:bootstrap:constitution <M>`

*(only if the repo has undocumented existing code, or ADRs/PRDs/specs outside the canonical
locations)* — `/dk:bootstrap:intake <M>`.

*(only if there is anything to index — the doc corpus above, or existing code)* — `/dk:bootstrap:baseline`

## 1. Requirements & product framing
`/dk:requirements:brainstorm <product, one line>` · `/dk:requirements:specify`

*(only if a product-direction, sizing, or competitive call is genuinely open)* —
`/dk:requirements:market <M>`, alongside `specify`'s assumption-mapping run.

**The scope gate** — `/dk:requirements:scope-gate`. **Blocking.**

*(only if this spec is unusually high-stakes)* — `/dk:requirements:premortem`

## 2. Architecture & tech stack
`/dk:arch:design`

**The architecture gate** — `/dk:arch:gate`. **Blocking.**

`/dk:arch:lanes`

**Session boundary** — the lane plugins load in the new session.

## 3. Research & roadmap
`/dk:roadmap:build <M>` — then check each phase's risk level, which sizes Part B.

## 4. Design system — *(once ever, only if this project has UI and no design system yet)*
`/dk:design:system <product>`

*(only if it stopped at a system-creation prompt, once you have the id)* —
`/dk:design:bind <uuid>`

---

# Part B — the per-phase loop, once per phase in the roadmap

## 5. Phase discovery
*(only if this milestone has shipped code, at any risk level)* — `/dk:discover:graph-update`, before
anything here or in step 7 queries the repo graph.

*(unless `small`)* — `/dk:discover:map <NN>`

*(only if `high`, or `map` found an open decision that needs research)* —
`/dk:discover:research <NN>`

## 6. Phase specs — *(conditional)*
*(only if this phase builds an AI/LLM system needing an eval contract, or has UI work)* —
`/dk:spec:phase <M> <NN> <NNN>`. With both, the two chains run concurrently inside it.

## 7. Plan the phase
`/dk:plan:write <NN>`

*(only if `high`, or you name a lens)* — `/dk:plan:review <NN>`. It does **not** run the gate.

*(unless `small`)* — `/dk:plan:gate <NN>` — **blocking.** Wave 1 does not start until
`gate_passed: true`, or the gate was skipped for a `small` phase.

## 8. Build it
`/dk:build:waves <NN> <MM>` · `/dk:build:tracks`. Tests run here; review waits for step 10.

*(only if you have 2+ independent tasks outside this plan — no written plan, no triaged bug list)*
— `/dk:build:adhoc`

*(only if this phase ships UI)* — `/dk:build:ui`, beside wave 1's non-UI tracks; only the UI tracks
wait on its handoff.

## 9. Debug — *(as needed)*
`/dk:debug:run <symptom>` — any time a step reports a failure.

## 10. Review
`/dk:review:cycle <NN> <branch>` — one review of the whole diff, one fix pass, then one re-check of
the fixes by the reviewers that had findings. Another round starts only while a P0 or P1 is open.
The limit is **3 rounds**, counting the first; a P0 or P1 still open then stops every mode and asks
you. P3, P4 and bugs older than the change are listed, not fixed.

*(only if you want a one-shot look at the current diff)* — `/dk:review:once`, never a substitute for
round 1.

## 11. Verify the goal
`/dk:verify:phase <NN>` — one read-only pass by one agent: the goal is met, the parts connect,
requirements have tests, the running app works. The eval audit runs beside it *(only if step 6 wrote
an AI eval contract)*.

*(only if verify came back `human_needed`)* — `/dk:verify:human`. **Blocking** — `human_needed` is
never a pass.

*(only if verify came back `gaps_found`, or the eval audit returned a BLOCKER)* —
`/dk:verify:remediate` builds the gaps and verifies again. The same gap surviving two cycles comes
to you.

*(only if this phase added or changed **primary** user flows)* — `/dk:verify:e2e <NN> <branch>`

**Session boundary** — run `learn` first. Then **back to step 5**;
when every phase is done, continue to Part C.

---

# Part C — close the milestone

## 12. Final review — the milestone gate
`/dk:final:gate <URL>` — **blocking.**

Security covers every phase, whatever its risk, against the project's threat model. Beside it: UI *(only if any phase shipped UI)*, devex *(only if it shipped an API, CLI or SDK)*, and
compliance *(only if regulated data or industry is in scope)*. The command asks which apply. Pentest
*(only if active exploitation is authorized in writing)* waits for the UI lane to release the app
URL. `cso` runs last, over the whole register; open threats block the ship.

## 13. Ship — open the PR, do not merge yet
**Stop at the PR**: step 14 documents the unmerged diff, then merges and deploys. Ship checks that
step 10 covers every commit it pushes; it does not repeat the review.

`/dk:ship:safety`

*(only if land-and-deploy has never been configured in this repo)* —
`/dk:ship:deploy-setup`, beside the rails above.

*(only if this milestone changed the deploy, infra, or runtime surface — or is the first to deploy
at all)* — `/dk:ship:infra`

**Now open the PR. Pick one path** — `/dk:ship:pr` (manual) **or** `/dk:ship:auto` (automated).
Mutually exclusive.

## 14. Document — while the PR is still open
**Run the doc chain in this order**; none of these replaces another.

`/dk:docs:sync` — its changelog half fires *(only if you took the manual path at step 13)*, and
it runs **alongside** `api`. `release` needs both back.

*(skip only if this milestone shipped no code-level public surface)* — `/dk:docs:api`

`/dk:docs:release` · `/dk:docs:verify`

*(then land it — only if you took the automated path at step 13)* — `/dk:docs:land`. If it hands
off, that is correct — fall through to the manual merge.

*(only if you took the manual path at step 13, or land handed off)* — `/dk:docs:merge`

## 15. Operate, retrospect, close
`/dk:close:health` · `/dk:close:operate` · `/dk:close:retro <Nd>` — set the window to the whole
milestone, not the 7-day default. Run `health`, `retro` and the product loop concurrently.

*(only if this milestone shipped user-facing changes with usage data behind them)* —
`/dk:close:product-loop`

*(only during a production incident)* — `/dk:close:incident`

*(only if the retro surfaced a repeated manual workflow, or the postmortem an unrehearsed failure
mode)* — `/dk:close:followups`.

*(only if you want maintenance running on a schedule in the cloud)* — `/dk:close:routines`

Only once nothing is on fire — `/dk:close:milestone <M>`

**Milestone 2+ starts over at step 0**, not step 1, answering `continuing` to the greenfield question.
Step 1 then takes its requirements from the backlog.
