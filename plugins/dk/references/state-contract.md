# The `dk` state contract

Read by `/dk:run` (the only writer) and `/dk:status` (read-only). No other command, agent or skill writes these
files, and no step command reads them: a step takes its facts from the records below. Guard 2 of `scripts/checks/pipeline-command-guards.sh` enforces that, which
keeps every step command runnable cold, standalone and out of order. Agents may read `STATE.md`, and work without it.

## Three tiers, routed by access pattern

The split is not "more state is better." Each tier exists because it is read at a **different
frequency**, and putting them in one file makes the cheap reads expensive.

| What | Where | Read |
|---|---|---|
| Next action, loop position | `.dk-state` | **every resume** |
| Milestone, phase, and what no other document holds (form: `dev-kit-core`'s `references/state-template.md`) | `docs/state/STATE.md` | session boundaries |
| Narrative — wave, gate and round history | `docs/state/journal/<NN>-<slug>.md` | **on demand only** |

The **journal is append-only and is never read on a normal resume.** Open it only when `next:`
points into it, or when a specific decision needs its history. That rule is the whole reason resume
stays cheap; ignoring it collapses the three tiers back into one slow file.

## `.dk-state` — the resume head

A **slim marker, not a journal.** Overwritten every step, never appended, and kept to **≤15 lines**.

```
stage: <0-15>            # last completed stage
mode: manual|auto|sleep
milestone: <id or ->
phase: <NN or ->         # set on entering stage 5, cleared at stage 12
round: <n or ->          # stage 10's review loop; the cap is 3 and a 4th must never open
verdict: <verdict of the last command that ran, or ->
next: "<one-line imperative for the next step; may name a journal file to read>"
# optional flags, omit when default:
# graphify: off
# wiki: off
```

**These keys only.** Never add `note`, `findings`, `wave_progress`, `history`, or any narrative
key — that is what the journal is for. A `.dk-state` that grows past 15 lines has become a journal
and stopped doing its job.

A skipped step, such as the plan gate on a `small` phase, goes to the journal with its reason and
leaves `verdict` alone, because later `on:` conditions read it. It is finished, not a missing gate
result.

`round` is a structured key rather than prose inside `next:` because stage 10's cap is a hard rule —
"never open a 4th round" — and a limit you must not exceed should not depend on parsing a sentence.

**The two flags are kill switches for the hook layer** (`../hooks/`), which is their only consumer.
`graphify: off` silences the graph hint and the post-merge refresh nudge; `wiki: off` silences the
vault query nudge and both ends of the wiki save queue. Omit them unless switching a capture layer
off — absent means on. Nothing else reads them, and no other flag key may be added here: a flag is
part of the closed key set, so it needs a consumer before it needs a name.

**Milestone options are not state.** Which optional steps a milestone wants, and whether it uses the
code graph, is in `docs/milestones/<M>/OPTIONS.md`: one `name: value` line each for `market`,
`premortem`, `product-loop`, `followups` (`on` or `off`) and `graph` (`on`, `off` or `compare`, which alternates over the phases that are not `small`; a `small` one is always off).
`/dk:bootstrap:constitution` writes it, the matching commands read it in their `precondition:`, and a
missing line is asked, never skipped, except `graph`, which then counts as off. `graphify: off` above only silences the hooks. Phase
measurements go to `docs/state/baselines/phase-metrics.jsonl`, written by `dk-measure.mjs`.

## `next:` is a pointer, not a payload

One line stating the next action. When history is needed to act on it, **name the journal file**
rather than inlining the history:

```
next: "review round 2 of 3 on branch feat/checkout — see journal/03-checkout.md §round-1"
```

On resume, `/dk:run` checks `next:` against the records, then acts on it. It does **not** re-derive position by
walking RUNBOOK.md — the deciding already happened when the line was written, and re-deriving a mid-loop
position from a linear spine is exactly where a resume goes wrong.

RUNBOOK.md still owns the *sequence*, and each command's `gate:` frontmatter still owns the
*decision*. `next:` records the outcome of applying those two, so it never becomes a third opinion:
if `next:` is missing or unparseable, fall back to locating `stage`/`phase` in RUNBOOK.md and
re-resolving the gate from frontmatter.

## When the pointer is behind

`.dk-state` is `/dk:run`'s own pointer. A step typed by hand does not move it, so it proves nothing about the
project. The records do, and they win:

| Fact | Record |
|---|---|
| Milestone | the branch, `milestone/<M>` |
| Planned, built | the phase's plan and SUMMARY files, the ticks in `ROADMAP.md` |
| Reviewed, verified | `reviews/round-*/findings.json`, the status in `VERIFICATION.md` |
| Final gate | `reports/final-gate.json` |
| PR | the branch's PR on the remote; if that cannot be read, it is unknown, not absent |

If they are further than `next:`, `/dk:run` says so, goes on from the records and rewrites the file.

## Writing it

`/dk:run` rewrites `.dk-state` after **every** step, appends one line to the journal, and writes
`docs/state/STATE.md` only at session boundaries and when a milestone closes. In `--sleep` it writes all three at a
session boundary and then continues through it; in `--manual` and `--auto` it writes them and stops.
A stop in the middle of a step goes to the journal, with what is done, decided and already tried, and
`next:` points at that entry.

These files hold the position. Lasting knowledge goes in the vault (`wiki/`, through `vault-save`), and
work outside the pipeline uses the `session-handoff` skill.

Driving by hand writes none of them, whichever step it is. `/dk:status` reports their absence as normal, not as an error.

**All three files are committed with the step's own work.** `/dk:run` writes them as soon as the verdict is known
and adds them to the step's last commit. When a step has nothing left to commit, they wait on disk for the next
commit; a crash loses nothing, because a resume reads the disk. They get a commit of their own,
`chore(dk): <command>, <verdict>`, only when they would otherwise stay behind: at a session boundary, on a
halting verdict, and before `ship:pr` or `ship:deploy`. Never amend a commit to add them: records name its sha.

The paths are exactly `.dk-state`, `docs/state/STATE.md` and `docs/state/journal/`. An agent that needs a clean
tree ignores these and nothing more, and so does the check that a review covers the branch. Two exceptions:

- On the default branch, before the milestone branch exists, they stay uncommitted.
- `/dk:close:milestone` moves the pointer before its PR opens. `/dk:run` writes and commits the state at that
  moment, pointing at the next milestone, and writes nothing after the merge.

## `.claude/dk-policy.yml` — answers for `--sleep`

The operator writes and commits it; no command edits it. One key per `gate: operator` command, without the
`/dk:` prefix. An `auto` command whose precondition cannot be evaluated looks up its answer the same way.

- Values: `run` or `skip`. For `ship:deploy` they are `approve-merge` or `skip`; `run` is not an approval.
- A step that repeats per phase may hold a map instead: phase numbers in quotes, and an optional `default`.
- Anything else, a missing key, or a phase with neither its own answer nor a `default` stops the run.

```yaml
gates:
  spec:phase:
    default: skip
    "03": run
  build:adhoc: skip
  review:once: skip
  ship:infra: run
  ship:pr: run                  # push the branch and open the PR
  ship:deploy: approve-merge    # merge if the readiness report has no blockers and no warnings
  close:incident: skip
  close:routines: skip
```
