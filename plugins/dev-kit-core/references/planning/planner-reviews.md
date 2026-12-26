# Replanning from reviews

Read each report you were given, normally `PHASE/reviews/<plan>.<lens>-review.md`. Then plan the phase
again with the findings as input; you are not limited to patching the old plans.

- A `BLOCKER` gets a task that settles it, or a stated reason why it is wrong.
- A `MAJOR` raised by two or more lenses is settled unless that would add scope nobody asked for.
- Judge the rest on merit.

Cite the finding in the task that settles it. Add to the `## PLANNING COMPLETE` return:

```markdown
### Review Feedback Addressed

| Concern | Severity | How addressed |
|---------|----------|---------------|

### Review Feedback Deferred

| Concern | Reason |
|---------|--------|
```
