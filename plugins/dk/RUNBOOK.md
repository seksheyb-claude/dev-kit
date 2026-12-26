# RUNBOOK: idea → shipped milestone, stage by stage

The ordered steps of a milestone. Type the commands yourself, or let `/dk:run` walk them. A command
names its asset, gate, mode and scope; the method, templates and paths live in the asset
(`scripts/checks/pipeline-command-guards.sh`).

**Session boundary** means `context-save`, then `/clear`; the next step opens with `context-restore`.
There are two: after step 2, because new lane plugins load in a new session, and at the end of each
phase. `--manual` and `--auto` stop there; `--sleep` writes state and continues.

## Gates

| Frontmatter | Decided by | Manual | Auto | Sleep |
|---|---|---|---|---|
| `gate: always` | nothing to decide | you run it | runs | runs |
| `gate: auto` + `precondition:` | the repo | you decide | runs or skips | runs or skips |
| `gate: verdict` + `on:` | the previous verdict | you decide | runs or skips | runs or skips |
| `gate: operator` + `asks:` | you | you decide | **stops, asks you** | policy answers, or hard stop |

A precondition exits `0` to run and `1` to skip; anything else means it cannot be evaluated, so it is
asked, like an operator gate. `blocking: true` means that no
mode passes a bad verdict.

## Milestone options

Step 0 asks once which optional steps this milestone wants and writes `OPTIONS.md` in the milestone's
folder: `market`, `premortem`, `product-loop`, `followups` (`on` or `off`) and `graph` (`on`, `off` or
`compare`). If the file or a line is missing, the step asks; `graph` then counts as off. A command you type yourself always runs.

## Phase risk

The roadmapper writes `**Risk:** <level> — <reason>` in each phase entry; you can change it. A command
that finds no line judges the level and says so.

- `high`: authentication, payments, data migration, secrets, new architecture, or hard to undo.
- `small`: a few files, no sensitive path, easy to undo.
- `normal`: everything else.

| Step | `small` | `normal` | `high` |
|---|---|---|---|
| 5 Discovery | skipped | a researcher or mappers, only if needed | the full set, both waves |
| 7 Plan checks | none | the plan gate | the plan gate plus the engineering lens |
| 10 Review | code review | code review | code review plus security review |

Model and effort start from each agent's default, and the level adjusts them. A diff on a critical
sensitive path is reviewed as `high` whatever the line says. No step lowers a level. The scope,
architecture and final gates block at every level.

---

# Part A — once per milestone

## 0. Bootstrap
`/dk:bootstrap:init myProject`, or `--here` to adopt an existing repo. Then start a session in it.

*(after a `dk` plugin update, in a project already scaffolded)* — `/dk:bootstrap:converge`. Exit `3`
means a file needs your decision.

`/dk:bootstrap:constitution <M>` — governance, `PROJECT.md` and the milestone options.

*(once per repo, only if it has existing code or documents)* — `/dk:bootstrap:intake <M>`

## 1. Requirements
`/dk:requirements:specify <idea, one line>` — one interview that ends in the approved spec.

*(option `market`)* — `/dk:requirements:market <M>`, before the scope gate.

**The scope gate** — `/dk:requirements:scope-gate`. **Blocking.**

*(option `premortem`)* — `/dk:requirements:premortem`

## 2. Architecture
`/dk:arch:design` — the SDD and the lane plugins for this stack.

**The architecture gate** — `/dk:arch:gate`. **Blocking.**

**Session boundary** — the lane plugins load in the new session.

## 3. Roadmap
`/dk:roadmap:build <M>` — researches first only for a new product, a new domain or an unproven
technology. Then check each phase's risk level, which sizes Part B.

## 4. Design system
*(once ever, only if the project has UI and no design system)* — `/dk:design:system <product>`. If it
stops at a system-creation prompt, run it again with the id.

---

# Part B — once per phase in the roadmap

## 5. Discovery
*(unless `small`)* — `/dk:discover:phase <NN>`. It first refreshes the code graph, if
`dk-measure.mjs graph <M> <NN>` prints `on`.

## 6. Phase specs
*(only if the phase has UI, or builds an AI system that needs an eval contract)* —
`/dk:spec:phase <M> <NN> <NNN>`

## 7. Plan
`/dk:plan:write <NN>`

*(only if `high`, or you name a lens)* — `/dk:plan:review <NN>`

*(unless `small`)* — `/dk:plan:gate <NN>`. **Blocking:** wave 1 waits for `gate_passed: true`.

## 8. Build
`/dk:build:waves <NN> <MM>` — every track, UI included, with its lane skill. Tests run here; review
waits for step 10.

*(only if you have 2+ independent tasks outside this plan)* — `/dk:build:adhoc`

## 9. Debug
*(when a step fails)* — `/dk:debug:run <symptom>`

## 10. Review
`/dk:review:cycle <NN> <branch>` — review, one fix pass, one re-check. Another round starts only while
a P0 or P1 is open. The limit is **3 rounds**, counting the first; one still open then stops every mode
and asks you.

*(only for a one-shot look at the diff)* — `/dk:review:once`, never instead of round 1.

## 11. Verify
`/dk:verify:phase <NN>` — one read-only pass over the goal, the connections, the tests and the running
app. When it passes, `dk-measure.mjs phase <M> <NN>` records the phase's metrics.

*(only on `human_needed`)* — `/dk:verify:human`. **Blocking**; it is never a pass.

*(only on `gaps_found`, an eval BLOCKER, or a failed human item)* — `/dk:verify:remediate`. The same
gap surviving two cycles comes to you.

*(only if primary user flows were added or changed)* — `/dk:verify:e2e <NN> <branch>`

**Session boundary** — run `learn` first. Then **back to step 5**; after the last phase, go to Part C.

---

# Part C — close the milestone

## 12. Final gate
`/dk:final:gate <URL>`. **Blocking.** Security across every phase, with UI, devex, compliance and
penetration-test lanes where they apply. Open threats block the ship.

## 13. Ship — open the PR, do not merge yet
*(only if the milestone changed infrastructure, deployment or the runtime, or is the first to deploy)* —
`/dk:ship:infra`

`/dk:ship:pr` — asks before it pushes. It checks that step 10 covers every commit; it does not review
again.

## 14. Document and deploy
`/dk:docs:update` — on the open PR, so the docs describe the real diff.

`/dk:ship:deploy` — merges after your yes, deploys and checks production. If something
is wrong it offers a revert; unattended, it stops with the revert commands ready.

## 15. Operate and close
`/dk:close:operate`

*(option `product-loop`)* — `/dk:close:product-loop`

*(only during a production incident)* — `/dk:close:incident`

*(option `followups`)* — `/dk:close:followups`

*(only to set up or change scheduled cloud maintenance: health, Sonar and others)* —
`/dk:close:routines`

Only once nothing is on fire — `/dk:close:milestone <M>`: the retrospective,
`dk-measure.mjs report <M>`, then the close.

**Milestone 2+ starts at step 0**, not step 1. Step 1 then takes its requirements from the backlog.
