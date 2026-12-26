# CONTEXT.md

The operator's decisions for one phase, at `docs/milestones/<M>/phases/<NN>-<slug>/CONTEXT.md`. The steps
that talk to the operator write it: `/dk:discover:phase`, `/dk:spec:phase` and `/dk:plan:write`. Agents only
read it. It exists once there is something to record, so a missing file means that nothing was decided yet and
is never an error.

```markdown
# Phase <NN>: <name> - Context

## Decisions
- **D-01:** {what was decided} — {why; the RESEARCH.md question it answers, if any} (confirmed YYYY-MM-DD)

## Claude's Discretion
- {assumption, unconfirmed}: {evidence}; if wrong: {consequence}

## Deferred Ideas
- {idea}: {why not in this phase}
```

- **Decisions** are locked. List only what the operator confirmed. Number on from the last ID and never reuse
  one; a decision that changes keeps its ID and says what it replaced.
- **Claude's Discretion** holds assumptions and choices that nobody confirmed. When the operator confirms one,
  move it to Decisions.
- **Deferred Ideas** stay out of the plan.

When an answer settles an entry under `## Open Questions` in `RESEARCH.md`, also write `**Answer (D-NN):**` and the
answer beside that entry, because the plan gate looks for it there.
