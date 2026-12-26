# UI-REVIEW.md

The phase review's UI report, written by `design-reviewer` in report-only mode to
`PHASE/reviews/UI-REVIEW.md`. The milestone design review reads it, so keep the headings and labels.

## Pillars, scored 1-4

| Pillar | Checks |
|---|---|
| Copywriting | CTA, empty, error and destructive copy against the contract; generic labels |
| Visuals | focal point, hierarchy, icon-only buttons labelled |
| Color | 60/30/10 split, accent only on its declared elements, hardcoded values. Without a UI-SPEC, accent on more than 10 elements is overuse |
| Typography | only declared sizes and weights. Without a UI-SPEC, more than 4 sizes or 2 weights |
| Spacing | the declared scale; arbitrary values |
| Experience Design | loading, error, empty and disabled states; confirmation of destructive actions |

4 is no issues, 3 minor issues with the contract substantially met, 2 notable gaps, 1 not met.

## Severity

Every finding carries one label.

- **BLOCKER:** pillar score 1, or a defect that breaks a user's task.
- **WARNING:** pillar score 2-3, or a defect that degrades quality without breaking a flow.
- **BELOW BAR:** real, but clears neither bar.

Every scored pillar has at least one finding that justifies the score. Every BLOCKER and WARNING goes
into Priority Fixes, however many there are, ordered by severity, then breadth of user impact, then
the lower pillar score, then the cheaper fix.

A finding that turns on taste, brand fit or how it feels in use is `needs_human_review: true`, whether
you saw it rendered or only in code. Still score it and write it, then list it under
`## Needs Human Review`, the only place the milestone review looks for it.

## Format

```markdown
# Phase {N} — UI Review

**Audited:** {date}
**Baseline:** {UI-SPEC.md / abstract standards}
**Screenshots:** {captured / not captured (no dev server)}

## Pillar Scores

| Pillar | Score | Key Finding |
|--------|-------|-------------|
| 1. Copywriting | {1-4}/4 | {one line} |
| 2. Visuals | {1-4}/4 | |
| 3. Color | {1-4}/4 | |
| 4. Typography | {1-4}/4 | |
| 5. Spacing | {1-4}/4 | |
| 6. Experience Design | {1-4}/4 | |

**Overall: {total}/24**

## Priority Fixes ({N} total)

1. **[BLOCKER] {issue}** — {user impact} — {concrete fix}

## Minor Recommendations
- **[BELOW BAR]** {finding} — {suggested change}

## Detailed Findings

### Pillar 1: Copywriting ({score}/4)
- **[BLOCKER|WARNING|BELOW BAR]** {finding with file:line}

{the same for pillars 2-6. Every finding starts with [BLOCKER], [WARNING] or [BELOW BAR], the same label as in Priority Fixes}

## Needs Human Review

| Pillar | Finding | Judgment the evidence can't settle | Evidence |
|--------|---------|------------------------------------|----------|

{keep the heading; if nothing was flagged, write "None — every finding was settled from evidence."}

## Registry Safety
{only when the registry check raised flags}

## Files Audited
```
