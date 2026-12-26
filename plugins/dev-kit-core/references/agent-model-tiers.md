# Agent Model & Effort Tiers

> Governs every agent definition under `agents/` in `dev-kit-core` and `dev-kit-data-ai`.
> Read this before adding a new agent or changing an existing one's `tools:`/scope.

## Model: no pins

No agent has a `model` pin — not in frontmatter, not in `complexity.config.json`, not at a
dispatch site. Every agent's model is scored from its dispatch descriptor's signals
(`references/model-routing.md`). All agents do judgment-shaped work, and a name is not a
better signal than the descriptor's own novelty, logic and ambiguity. Frontmatter applies
even to dispatches that bypass the router, so a pin there would let one agent get two
different answers.

## Effort: floors only

Effort floors live in the `agents` block of `plugins/dk/scripts/complexity.config.json`. A floor
raises a low score and never lowers a higher one. Scoring stops at `high`; only the operator
can name `xhigh` or `max`.

Do not add an `effort:` frontmatter key. The harness honours it, but it would bypass the
router: effort is passed per dispatch from the router's decision.

## Never downgrade

These agents feed a gate that can block a phase, milestone, or ship, or produce a verdict
whose false negative (vulnerability shipped, broken integration merged, non-compliant
release approved) is not cheaply caught downstream.

| Floor | Agents |
|---|---|
| `high` | `security-auditor`, `penetration-tester` |
| `medium` | `code-review-gate`, `compliance-auditor`, `gate-automation`, `gate-plan-review`, `gate-reverse-engineer`, `ui-checker`, `verifier`, `integration-checker`, `nyquist-auditor`, `design-reviewer`, `ui-auditor`, `eval-auditor`, `plan-reviewer` |

`plugins/dk/scripts/tests/agents-config-consistency.test.sh` guards this list against the
config, and fails on any model pin in either place. Change the config and this table
together.

## Adding a new agent

1. Give it no `model:` and no `effort:` in frontmatter.
2. If its output can block a gate, add it to the table above with a `medium` floor and to
   the config. A `high` floor is for security-critical agents only.

## Fan-out cost

An agent's cost can come from how many times it is dispatched, or how many files it reads,
rather than its tier. Bound that in the dispatching command (a fan-out cap) or in the
prompt (a cap on files per dispatch), not with a model pin.
