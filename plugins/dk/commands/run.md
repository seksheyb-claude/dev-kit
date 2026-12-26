---
description: The orchestrator — walk the RUNBOOK from the current position. Manual stops at every step; auto stops at operator gates; sleep stops at nothing.
argument-hint: "[--manual | --auto | --sleep] [--from <stage>]"
---
Read `.dk-state` and act on its `next:` line — that is the resume path, and it needs no walk of
RUNBOOK.md. Only when `next:` is missing or unparseable, locate `stage`/`phase` in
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
- `gate: operator` — see mode table below.
- A skip is a decided result, not a missing one. When a false precondition, or the command's own
  judgment, skips a step, note `skipped` and the reason in the journal and go on, blocking gate
  or not: a `small` phase builds without a plan gate, so do not look for `gate_passed`. Leave
  `verdict:` as the last command that ran, because later `on:` conditions read it. A blocking gate
  that ran and returned no verdict has not been skipped and has not passed.
- `blocking: true` — a REVISE/BLOCKER/UNSOUND/`gate_passed: false`/`human_needed` verdict, or a P0/P1
  still open after review round 3, halts the walk in every mode, including sleep. Report and stop.

**Mode governs stop-frequency, nothing else:**

| Mode | Stops at |
|---|---|
| `--manual` | **every step** — show the command, its body, and its gate; wait for run / skip / edit / stop |
| `--auto` | `gate: operator` steps only |
| `--sleep` | nothing — read the answer for each `gate: operator` from `.claude/dk-policy.yml`; if a gate has no entry there, **stop**, do not assume |

**After each step**, append the command, its verdict and the timestamp to
`docs/state/journal/<NN>-<slug>.md`, and rewrite `.dk-state` — including a fresh `next:` naming the
step you just decided on. Keep `next:` a pointer: when acting on it needs history, name the journal
file rather than inlining the history.

**At a session boundary** — only where RUNBOOK.md marks one — write `docs/state/STATE.md` and run
`context-save` first, in every mode. Then:

- `--manual` and `--auto`: **stop.** Tell the operator to `/clear` and re-run `/dk:run`.
- `--sleep`: continue on automatic compaction. Sleep stops only at `gate: operator` with no policy
  answer, or on a blocking verdict.

Position lives on disk either way, so the walk resumes exactly where it stopped.

Never inline a step's prompt yourself: dispatch the actual `dk` command so there is exactly one copy
of every prompt.
