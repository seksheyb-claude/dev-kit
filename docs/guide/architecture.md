# Architecture: how the parts fit

Read [the pipeline](pipeline.md) first. This guide says how DevKit produces it.

## 1. Four asset types

- **Skills** hold the method and knowledge. They load into the agent that is running.
- **Agents** run work in a fresh context. Each has its own tools, model, effort and output format. An agent
  can list skills that it always loads.
- **Commands** start an agent or a skill. A `/dk:` step command stays short: a guard limits its body to
  12 lines. `dev-kit-core` commands are for one-off use.
- **`dk`** puts the steps in order. The order is in the [RUNBOOK](../../plugins/dk/RUNBOOK.md). Each step
  command also runs on its own, without state files. Only `/dk:run` and `/dk:status` read them.

Each capability has one home. The rules for paths between plugins are in
[`plugin-paths.md`](../../plugins/dev-kit-core/references/plugin-paths.md).

## 2. Models and effort

The rules are in [`model-routing.md`](../../plugins/dev-kit-core/references/model-routing.md).

- Each agent file sets its default `model` and `effort`.
- Phase risk moves the effort one step: down for `small`, up for `high`. It stays between `low` and `high`.
- Security agents, `verifier`, `code-review-gate` and the finding verifier in `cso` are never lowered.
- A model or effort that you name wins. Only you can ask for `xhigh` or `max`.
- A workflow script takes `args.routing` for the agents that differ from their default.
- Build and bug-fix tracks are scored from the signals in the plan by `complexity-score.mjs`. The plan gate
  fails a track that is set below its score.

## 3. Parallel work

Work runs in waves of tracks. A wave waits for all its tracks. Two or more units of the same fan-out run
through a `Workflow` script. One unit is normally a plain `Agent` call. The scripts and their exceptions are
in the [workflow index](../../plugins/dev-kit-core/references/workflows/README.md).

Only `sprint-execution` and `bugfix-wave` use worktrees, because their tracks commit at the same time. In
`sprint-execution`, the orchestrator merges. In `bugfix-wave`, each track merges itself. Its script needs a
`rules` argument with the track rules.

## 4. Plan review

One `plan-reviewer` agent takes one of four lenses: `eng`, `design`, `devex` or `goal-backward`. Each lens is
a skill. There is no scope lens, because the scope gate settles scope before planning.

## 5. State

`/dk:run` writes three files and commits them after each step.

| File | Holds | Read |
|---|---|---|
| `.dk-state` | The next action and position, at most 15 lines | on every resume |
| `docs/state/STATE.md` | Milestone, phase and open decisions | at session boundaries |
| `docs/state/journal/<NN>-<slug>.md` | History of waves, gates and rounds | only when needed |

The schema and the `--sleep` policy file are in the
[state contract](../../plugins/dk/references/state-contract.md).

Lasting knowledge goes in the vault, `wiki/`. The `vault-save` and `vault-query` skills write and read it.
`dk` hooks remind Claude to save and to search. Outside the pipeline, `session-handoff` carries unfinished
work to a new session.

## 6. Quality

- **Risk scaling.** A step reads the phase's `**Risk:**` line. If the line is missing, the command judges it.
- **Options.** A precondition reads `OPTIONS.md`. A missing answer means ask, never skip silently.
- **One home for each check.** Builders run tests. The review finds bugs and security problems in the diff.
  Verification checks the goal. The final gate checks security across the milestone.
- **Review loop.** Reviewers read one frozen commit. One fix pass follows. A new round starts only while
  something serious or unfinished remains, at most 3 rounds. A reviewer that failed never counts as clean.
- **Measurement.** `dk-measure.mjs` writes one line per verified phase. A value it cannot measure is `null`.
- **Guard scripts.** The scripts in `scripts/checks/` test the structural rules of this repo.
