# ADR template

One decision per file, in `docs/global/architecture/adr/NNNN-<slug>.md`. There is one bank for the project,
never one per milestone or phase. `NNNN` is the next free number, such as `0007-use-postgresql.md`.

```markdown
# ADR-NNNN: <the decision in a few words>

## Status
Proposed | Accepted | Deprecated | Superseded by ADR-NNNN

## Context
<The problem, the requirements and the limits that force a decision.>

## Decision
<What we do.>

## Alternatives Considered
<At least one real option, and the evidence that ruled it out: a benchmark, a licence term, a limit, a price.>

## Consequences
<What becomes easier, what it costs, and what becomes harder later.>

## Reversibility
<Easy or hard to undo, and what undoing it would take.>
```
