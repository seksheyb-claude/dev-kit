---
name: assumption-mapping
description: Use when identifying and prioritizing risky assumptions in a product idea, feature, or strategy before committing engineering effort. Invoke to surface hidden assumptions, score them by importance and evidence, and design the cheapest experiments to test the riskiest ones first. Triggers on "assumptions", "what could go wrong", "validate", "riskiest assumption", "de-risk", "assumption map".
license: MIT
metadata:
  version: "1.0.0"
  domain: product-strategy
  triggers: assumptions, riskiest assumption, de-risk, validate idea, assumption map, product validation, VUBF, experiment design
  role: strategist
  scope: analysis
  output-format: document
  related-skills: ab-test-analysis, backlog-grooming, growth-loops
---

# Assumption Mapping

Find what must be true for the idea to succeed, and which of those to test before engineering effort goes in.

## Categories (VUBF)

- **Value**: will customers want it?
- **Usability**: can they work out how to use it?
- **Business viability**: can it sustain a business (cost, pricing, who buys)?
- **Feasibility**: can we build it (data, latency, team, timeline)?

## Scoring and ranking

Score each assumption for importance to success and for the evidence we have now, each H/M/L.

| Importance | Evidence | Action |
|---|---|---|
| High | Weak | Test immediately |
| Low | Weak | Test eventually |
| High | Strong | Monitor |
| Low | Strong | Ignore for now |

Pick the top 3 to 5. For each give the assumption, its riskiest form, the cheapest experiment, the metric that means validated, and what invalidation means for the product.

## Parallel Extraction

For a spec longer than about a page, extract the four categories in parallel; for a single feature or short spec, do it inline.

| Categories | Dispatch |
|---|---|
| All 4 | The Workflow below, mandatory |
| Re-running 1 to 3 dropped ones | One inline `Agent` call each; the script refuses a partial set |

Write each category's full extraction prompt yourself; the script holds no definitions or rubric. Each prompt must require this exact JSON, with single letters: `{ assumptions: [{ assumption, importance: "H"|"M"|"L", evidence: "H"|"M"|"L", source }] }`.

Model and effort: agent defaults, adjusted for this phase's risk per ${CLAUDE_PLUGIN_ROOT}/references/model-routing.md.

```js
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/assumption-map.workflow.mjs", args: {
  categories: [
    { key: "value", prompt: "..." },
    { key: "usability", prompt: "..." },
    { key: "business", prompt: "..." },
    { key: "feasibility", prompt: "..." },
  ],
} })
```

`dev-kit-core-root` prints `<dev-kit-core>`. Resume a dead run with `Workflow({ scriptPath, resumeFromRunId: "<runId>" })`; re-run any `missingCategories` inline.

Rank only after all four are back, in this turn: "riskiest" is a claim across the whole set, so no subagent returns a top 3.

## Output

Write `docs/milestones/<M>/research/ASSUMPTIONS.md`: a table (ID `A-01` and on, Assumption, Category, Importance, Evidence, Priority, Status), then the top 3 to 5 with their experiments and decision rules. Status starts as `unknown`; `/dk:close:product-loop` changes it to `validated` or `invalidated`. In an existing file, keep the IDs and update the rows.
