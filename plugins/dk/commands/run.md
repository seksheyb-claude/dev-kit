---
description: The orchestrator — walk the RUNBOOK from the current position. Manual stops at every step; auto stops at operator gates; sleep takes operator answers from the policy file.
argument-hint: "[--manual | --auto | --sleep] [--from <stage>]"
---
Read `.dk-state`, check its `next:` line against the records (state contract, "When the pointer is behind"),
and act on it — that is the resume path, and it needs no walk of RUNBOOK.md. Only when `next:` is missing,
unparseable or behind the records, locate `stage`/`phase` in
`${CLAUDE_PLUGIN_ROOT}/RUNBOOK.md` and re-resolve the gate from frontmatter instead. Parse
`$ARGUMENTS` for the mode; absent one, use the mode recorded in `.dk-state`, defaulting to
`--manual`.

`${CLAUDE_PLUGIN_ROOT}/references/state-contract.md` is the schema for all three state files —
closed key set, ≤15 lines, overwritten never appended. Follow it exactly; do not invent keys.

**Resolve the next step's gate from its command frontmatter, never from RUNBOOK prose:**

- `gate: always` — run it.
- `gate: auto` — run `precondition:` as a shell test in the repo root, with `<M>` and `<NN>`
  replaced by the current milestone and phase. Exit `0` runs the step and `1` skips it. Any other
  exit, or no `precondition:`, means it could not be evaluated: treat the step as `gate: operator`
  and use its `asks:` (in `--sleep`, the policy answers or the run stops). A milestone option with no
  answer in `OPTIONS.md` exits `2` for this reason, so it is asked, never skipped.
- `gate: verdict` — run only if `on:` matches the last recorded verdict in `.dk-state`.
- `gate: operator` — see mode table below. When you ask, give your recommended answer and the evidence for it.
- A skip is a decided result, not a missing one. When a false precondition, or the command's own
  judgment, skips a step, note `skipped` and the reason in the journal and go on, blocking gate
  or not: a `small` phase builds without a plan gate, so do not look for `gate_passed`. Leave
  `verdict:` as the last command that ran, because later `on:` conditions read it.

**These verdicts halt the walk in every mode, sleep included.** Record the step as below, report, and stop:

- `REVISE`, `BLOCKER` (the final gate's too), `UNSOUND` or `gate_passed: false`, from a `blocking: true`
  command;
- a review that ended in `ask_operator` or did not finish;
- a verification gap or eval BLOCKER still open after two remediation cycles;
- `decision_needed`, from any command: nobody answered an open decision that the plan depends on;
- a command that stopped before its result: `BLOCKED` (also as `ROADMAP BLOCKED` and the like), `STOP`,
  `CHECKPOINT REACHED`, `INVESTIGATION INCONCLUSIVE`, `REVERTED`, a system-creation prompt, or a plugin that has to
  load first. Point `next:` at the same step and say what it waits for;
- `human_needed` from any command, flagged or not, when an open item has `needed_before: next-phase` or no such
  field. Run `/dk:verify:human` first, so that the list is shown; only the operator's own answers clear it. With
  only `final-gate` items open, go on with the phase's remaining steps and the next phase. The phase is still not
  passed, and `/dk:verify:human` asks for all of them before step 12, where an unanswered one halts;
- no verdict at all from a `blocking: true` command that ran.

**Mode governs stop-frequency, nothing else:**

| Mode | Stops at |
|---|---|
| `--manual` | **every step** — show the command, its body, and its gate; wait for run / skip / edit / stop |
| `--auto` | `gate: operator` steps only |
| `--sleep` | no step — take the answer for each `gate: operator` from `.claude/dk-policy.yml` (form and values: the state contract). A missing file, key or phase answer, or a value the contract does not list, is a **stop**; do not assume |

**Branch.** All work of milestone `<M>` happens on `milestone/<M>` in the main working tree, and after its
PR has merged on `milestone/<M>-close`. Before each step, check that you are on that branch, and pass its
name to every command that takes a `[branch]`.

**After each step:**

1. As soon as the verdict is known, append the command, its verdict and the timestamp to
   `docs/state/journal/<NN>-<slug>.md`, and rewrite `.dk-state`, including a fresh `next:` naming the step you
   just decided on. Keep `next:` a pointer: when acting on it needs history, name the journal file.
2. Put the state files in the step's last commit, with any document it left uncommitted. If nothing else is left
   to commit, leave them on disk for the next one; the state contract lists when they get their own. Source
   changes a step left mean that it did not finish; look before you commit those.

Commit nothing on the default branch; until `bootstrap:constitution` creates the milestone branch, leave
the state files uncommitted. In `close:milestone`, write and commit the state, already pointing at the
next milestone, when it moves the pointer: nothing may be written after its PR merges.

**At a session boundary** — only where RUNBOOK.md marks one — write and commit
`docs/state/STATE.md` first, in every mode, in the form of `$(dev-kit-core-root)/references/state-template.md`. Then:

- `--manual` and `--auto`: **stop.** Tell the operator to `/clear` and re-run `/dk:run`.
- `--sleep`: continue on automatic compaction, except after step 2 when `arch:design` enabled a plugin
  that this session has not loaded: stop there, because the build needs it. Otherwise sleep stops only at `gate: operator` with no valid
  policy answer, or on a halting verdict.

Position lives on disk either way, so the walk resumes exactly where it stopped. If you must stop in the middle
of a step, for example because context is running out, write what is done, decided and already tried to the journal,
point `next:` at that entry, and commit both.

Never inline a step's prompt yourself: dispatch the actual `dk` command so there is exactly one copy
of every prompt.
