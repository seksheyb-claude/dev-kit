# Source audit

Check the plan set against four sources before you return:

| Source | Items |
|---|---|
| GOAL | The phase goal in `docs/milestones/<M>/ROADMAP.md` |
| REQ | Every requirement ID on the phase's `**Requirements:**` line, described in `REQUIREMENTS.md` |
| RESEARCH | Features and constraints in `PHASE/RESEARCH.md` |
| CONTEXT | Every `D-XX` decision in `PHASE/CONTEXT.md` |

Not gaps: deferred ideas, items assigned to another phase, and research marked out of scope or future
work.

If every item is covered in full, return `## PLANNING COMPLETE`. If not, keep the plans you wrote and
return:

```markdown
## ⚠ Source Audit: Unplanned Items Found

1. **{SOURCE} {ID}: {item}** (from {file}, section "{section}")
   - Why it is not planned: {missing information, or depends on unbuilt work}
   - Options: A) add a plan  B) split the phase  C) defer it, if you confirm

Waiting for your decision before the plan set is final.
```
