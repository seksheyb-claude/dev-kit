---
description: Discovery wave 2 — one advisor-researcher per open decision, plus the pattern-mapper on a high-risk phase.
argument-hint: "[NN]"
gate: verdict
on: "discover:map reported risk high, or an open decision that needs research before planning"
---
For phase <NN>, send one advisor-researcher to each open decision wave 1 left that needs research. On a `high` phase add the pattern-mapper, even when no decision is open. Only the pattern-mapper writes, so fold the advisors' tables in yourself.

| Units to dispatch | Route |
|---|---|
| **2 or more** | **Workflow script — mandatory.** `@references/workflows/discovery-research.workflow.mjs` |
| Exactly 1 | Plain inline `Agent` call — a Workflow for one agent is pure overhead |

**Model routing (mandatory, before dispatch).** Per references/model-routing.md § The routing step: build one descriptor per agent role — `advisor-researcher`, and `pattern-mapper` when it runs — surface "workflow", profile research, signals declared per that doc's profile tables; write them keyed by role to a temp JSON; run `model-route.mjs --caller discover:research --batch <file>`; forward the output verbatim as `args.routing` on the Workflow call. "inherit" is a router decision — never skip the step to get it.

```js
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/discovery-research.workflow.mjs", args: {   // resolve <dev-kit-core> with the bare command dev-kit-core-root
  grayAreas: [{ name, description }], phaseContext, projectContext, phase: "<NN>",   // all required
  patternMapper, calibrationTier } })   // optional — patternMapper: false below high risk (default true); calibrationTier from CLAUDE.md, default "standard"
```

The script rejects more than 5 open decisions. Pick the 5 with the highest blast radius (architecture, security, payments, auth, then whatever is most expensive to unwind) and fold the rest into one combined advisor or a follow-up wave.
