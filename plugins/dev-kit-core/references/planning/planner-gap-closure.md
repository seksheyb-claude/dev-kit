# Gap closure

Plans that close what verification or user testing found.

1. Read the `gaps:` list in `PHASE/VERIFICATION.md`, and `PHASE/UAT.md` if its status is `diagnosed`.
   Each gap says what failed, why, where, and what is missing. Ignore `deferred:`; a later phase has it.
2. Read the phase's SUMMARY files to see what was built.
3. Find the cause of each gap: the plan was wrong, the build missed it, or something it relied on
   changed. Plan for the cause.
4. Group gaps that share files or a cause. Number the plans on from the highest `<MM>` in the phase,
   and add `gap_closure: true` to their frontmatter.
5. The first gap plan holds a Parallel Execution Map for the gap plans only. Waves start at 1. Leave
   the finished plans alone.

Each task's `<done>` is the behaviour that failed, now true. A gap for a missing test is a task that
writes that test.

Return:

```markdown
## GAP CLOSURE PLANS CREATED

**Phase:** {phase-name}
**Closing:** {N} gaps from {VERIFICATION|UAT}.md

| Plan | Gaps addressed | Files |
|------|----------------|-------|
```
