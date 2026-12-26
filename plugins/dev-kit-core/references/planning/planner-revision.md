# Revision

`<revision_context>` holds issues from a plan check, each with `plan`, `dimension`, `severity`,
`description` and `fix_hint`. Edit the existing plans to settle those issues and leave the rest as it
is. If an issue is wrong, say why instead of changing the plan.

After a change to files, dependencies or signals, update the waves and the execution map, and run
`complexity-score.mjs <lowest-numbered plan> --gate` again.

Commit the plans you changed: `fix(<NN>): revise plans from review`.

Return:

```markdown
## REVISION COMPLETE

**Issues addressed:** {N}/{M}

| Plan | Change | Issue |
|------|--------|-------|

### Unaddressed Issues

| Issue | Reason |
|-------|--------|
```
