---
description: Parallel dispatch for independent tasks that have no written plan.
gate: operator
asks: "Are there 2+ independent tasks outside this plan — no written plan, no triaged bug list?"
---
Use the dispatching-parallel-agents skill instead. For one mechanical change across many files, use
sprint-execution's "Large mechanical changes" section.

**Model routing (mandatory, before dispatch).** Per references/model-routing.md § The routing step (Surface A): build one descriptor per agent role, not per task, with `surface: "agent"` and signals from that doc's profile tables; run `model-route.mjs --caller build:adhoc --batch <file>`. For each role, pass the returned `model` on the `Agent` call unless it is `"inherit"`, and pass `effortParam` as the call's `effort`; if it is `null`, put the matching effort prompt block (§6) in the agent's prompt. If the work matches a script under `references/workflows/`, use that script's skill, which does its own routing.
