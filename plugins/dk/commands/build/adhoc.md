---
description: Parallel dispatch for independent tasks that have no written plan.
gate: operator
asks: "Are there 2+ independent tasks outside this plan — no written plan, no triaged bug list?"
---
Start one agent per task, all in one message. Give each the task, its files, what it must not touch and what
to return; it knows nothing of this conversation. Tasks that share files or may share a cause go to one agent.
When they return, check the diff and run the tests yourself: a report is not proof. For one mechanical change across many files, use
sprint-execution's "Large mechanical changes" section instead. If the work matches a script under
`$(dev-kit-core-root)/references/workflows/`, use that script's skill. The finished work ends up committed on the current branch.
Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md. For
a general agent, which has no file, pass both `model` and `effort` from that page's work table.
