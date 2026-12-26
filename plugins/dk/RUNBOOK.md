# RUNBOOK: idea → shipped milestone, stage by stage

The ordered steps of a milestone. Type the commands yourself, or let `/dk:run` walk them. A command
names its asset, gate, mode and scope; the method, templates and paths live in the asset
(`scripts/checks/pipeline-command-guards.sh`).

**Session boundary** means that `/dk:run` writes the position to disk and you `/clear`; the next step starts from
the documents. By hand, use the `session-handoff` skill first if something is only in the conversation.
There are two: after step 2, because new lane plugins load in a new session, and at the end of each
phase. `--manual` and `--auto` stop there. `--sleep` writes state and continues, except after step 2 if
that step enabled a plugin.

**Branches.** Step 0 creates `milestone/<M>`, and all work up to the merge happens there, in the main
working tree. Only build and fix tracks get worktrees. Each step commits the documents it wrote. The merge
creates `milestone/<M>-close` for everything after it, which reaches the default branch through one small PR
in the last step. Where a command takes a branch, it is `milestone/<M>`.

## Gates

| Frontmatter | Decided by | Manual | Auto | Sleep |
|---|---|---|---|---|
| `gate: always` | nothing to decide | you run it | runs | runs |
| `gate: auto` + `precondition:` | the repo | you decide | runs or skips | runs or skips |
| `gate: verdict` + `on:` | the previous verdict | you decide | runs or skips | runs or skips |
| `gate: operator` + `asks:` | you | you decide | **stops, asks you** | policy answers, or hard stop |

A precondition exits `0` to run and `1` to skip; anything else means it cannot be evaluated, so it is
asked, like an operator gate. A question comes with a recommended answer. `blocking: true` means that no mode passes a bad or missing verdict. Sleep mode
takes its answers from `.claude/dk-policy.yml`; the form is in `references/state-contract.md`.

## Milestone options

Step 0 asks once which optional steps this milestone wants and writes `OPTIONS.md` in the milestone's
folder: `market`, `premortem`, `product-loop`, `followups` (`on` or `off`) and `graph` (`on`, `off` or
`compare`). If the file or a line is missing, the step asks; `graph` then counts as off. A command you type yourself always runs.

## Phase risk

The roadmapper writes `**Risk:** <level> — <reason>` in each phase entry; you can change it. A command
that finds no line judges the level and says so.

- `high`: authentication, payments, data migration, secrets, new architecture, or hard to undo. The first code of a
  new app on its approved design is not new architecture.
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

## Closing a phase

The step of stage 11 that ends a phase does this, in the same commit as `VERIFICATION.md`:

- On `passed`: set the phase's requirements to `Complete` in the milestone's `REQUIREMENTS.md`, and tick the phase
  in `ROADMAP.md`, its Progress row included.
- On `passed`, or on `human_needed` with only `final-gate` items open: run `dk-measure.mjs phase <M> <NN>`. If it is
  missing or fails, note that and go on; it never changes the verdict.

If a later step finds a gap in that phase, untick it and set the requirements the gap names back to `Pending`.

---

# Part A — once per milestone

## 0. Bootstrap
`/dk:bootstrap:init myProject`, or `--here` to adopt an existing repo. Then start a new session in it, with
`--here` too, so that the plugins it enabled load.

*(after a `dk` plugin update, in a project already scaffolded)* — `/dk:bootstrap:converge`. Exit `3`
means a file needs your decision.

`/dk:bootstrap:constitution <M>` — the milestone branch, governance, `PROJECT.md`, the milestone options, CI and the remote.

*(once per repo, only if it has existing code or documents)* — `/dk:bootstrap:intake <M>`

## 1. Requirements
`/dk:requirements:specify <idea, one line>` — one interview that ends in the approved spec.

*(option `market`)* — `/dk:requirements:market <M>`, before the scope gate.

**The scope gate** — `/dk:requirements:scope-gate`. **Blocking.**

*(option `premortem`)* — `/dk:requirements:premortem`

## 2. Architecture
`/dk:arch:design` — the SDD and the lane plugins this milestone needs.

**The architecture gate** — `/dk:arch:gate`. **Blocking.**

**Session boundary** — the lane plugins load in the new session.

## 3. Roadmap
`/dk:roadmap:build <M>` — researches first only for a new product, a new domain or an unproven
technology. Then check each phase's risk level, which sizes Part B.

## 4. Design system
*(only if the project has UI and no design system is bound)* — `/dk:design:system <product>`. If it
stops at a system-creation prompt, run it again with the id. A DESIGN.md kept without Claude Design counts as settled.

---

# Part B — once per phase in the roadmap

## 5. Discovery
*(unless `small`)* — `/dk:discover:phase <NN>`. It first refreshes the code graph, if
`dk-measure.mjs graph <M> <NN>` prints `on`, and ends by asking you every decision still open. Your answers
go in the phase's `CONTEXT.md`; for a `small` phase, the plan step writes them.

## 6. Phase specs
*(only if the phase has UI, or builds an AI system that needs an eval contract)* —
`/dk:spec:phase <M> <NN> <NNN>`. A UI spec that its checker blocks twice stops here.

## 7. Plan
`/dk:plan:write <NN> <branch>`

*(only if `high`, or you name a lens)* — `/dk:plan:review <NN>`

*(unless `small`)* — `/dk:plan:gate <NN>`. **Blocking:** wave 1 waits for `gate_passed: true`.

## 8. Build
`/dk:build:waves <NN>` — every plan of the phase, every track, UI included, with its lane skill. Tests run here; review
waits for step 10.

*(only if you have 2+ independent tasks outside this plan)* — `/dk:build:adhoc`

## 9. Debug
*(when a step fails)* — `/dk:debug:run <symptom>`

## 10. Review
`/dk:review:cycle <NN> <branch>` — review, one fix pass, one re-check. Another round starts only while
a P0 or P1 is open or a check did not finish. The limit is **3 rounds**, counting the first. **Blocking:** one still open then, or an
unfinished review, stops every mode and asks you.

*(only for a one-shot look at the diff)* — `/dk:review:once`, never instead of round 1.

## 11. Verify
`/dk:verify:phase <NN> <branch>` — one read-only pass over the goal, the connections, the tests and the running
app. Whichever step of this stage ends the phase also closes it; see Closing a phase.

*(only on `human_needed` with an item marked `needed_before: next-phase`, from this step, remediation or the
end-to-end step)* — `/dk:verify:human <NN>`, which records your answers. **Blocking.** Items marked `final-gate`, such
as looks or a real phone, wait for stage 12. Until they are answered the phase is `human_needed`, never passed, and
the next phase may start.

*(only on `gaps_found`, an eval BLOCKER, a failing end-to-end flow, or a failed human item)* — `/dk:verify:remediate`.
**Blocking:** the same gap surviving two cycles comes to you.

*(only if the phase has UI)* — `/dk:verify:e2e <NN> <branch>`, which skips itself when no primary user flow needs a
new browser test. A failing or missing flow is a gap and goes to remediation; a flow that could not run goes to you.
This step runs once per phase.

**Session boundary** — first save lessons that outlast the phase with `vault-save`, and commit them. Then **back to step 5**; after the last phase, go to Part C.

---

# Part C — close the milestone

## 12. Final gate
*(only if a phase still has an unanswered human item)* — `/dk:verify:human`, first: every such item of the milestone,
in one list. **Blocking.** An item you report as failed goes to `/dk:verify:remediate` for its phase.

*(only if the milestone changed infrastructure, deployment or the runtime, or is the first to deploy)* —
`/dk:ship:infra`, next, so that the gate covers it.

`/dk:final:gate <URL>`. **Blocking.** Security across every phase, with UI, devex, compliance and
penetration-test lanes where they apply. Open threats, failed lanes and checks that did not run block the
ship. If code changes after it, run it again: the PR and the merge both check that it still holds.

## 13. Ship — open the PR, do not merge yet
`/dk:ship:pr` — asks before it pushes. It checks that step 10 covers every commit; it does not review
again.

## 14. Document and deploy
`/dk:docs:update` — on the open PR, so the docs describe the real diff.

`/dk:ship:deploy` — merges after your yes, deploys and checks production. If something
is wrong it offers a revert; unattended, it stops with the revert commands ready.

## 15. Operate and close
*(only after a production deployment)* — `/dk:close:operate`, which measures and reports. A fix goes to the backlog.

*(option `product-loop`)* — `/dk:close:product-loop`

*(only during a production incident)* — `/dk:close:incident`

*(option `followups`)* — `/dk:close:followups`

*(only to set up or change scheduled cloud maintenance: health, Sonar and others)* —
`/dk:close:routines`

Only once nothing is on fire — `/dk:close:milestone <M>`: the retrospective,
`dk-measure.mjs report <M>`, the close PR, which merges after your yes, and the tag.

**Milestone 2+ starts at step 0**, not step 1. Step 1 then takes its requirements from the backlog.
