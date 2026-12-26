# Chunked planning

`CHUNKED_MODE=true` splits planning into short runs, so that a hang loses one plan and not all of them.
The prompt says which run this is.

**outline-only**: write only `PHASE/<NN>-PLAN-OUTLINE.md`, holding the table below, and return:

```markdown
## OUTLINE COMPLETE

**Phase:** {phase-name}
**Plans:** {N} plan(s) in {M} wave(s)

| Plan ID | Objective | Wave | Depends On | Requirements |
|---------|-----------|------|------------|--------------|
```

**single-plan**: write exactly one `PHASE/<NN>-<MM>-PLAN.md` from its outline row. The orchestrator
commits it. The run that writes the last plan also puts the Parallel Execution Map in the
lowest-numbered plan. Return:

```markdown
## PLAN COMPLETE

**Plan:** <NN>-<MM>
**Objective:** {brief}
**File:** PHASE/<NN>-<MM>-PLAN.md
**Tasks:** {N}
```

To resume, keep an existing outline and skip any plan already on disk.
