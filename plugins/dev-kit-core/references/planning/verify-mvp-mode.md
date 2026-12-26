# Verifying an MVP phase

For a phase with `**Mode:** mvp` in the roadmap. Its goal is a user story: `As a [role], I want to
[capability], so that [outcome].` If the goal is not in that form, report it and stop; without the
story there is nothing to verify against.

Check in this order:

1. **The user's path, always.** Turn the story into steps a user takes: open, fill, click, see. No HTTP
   verbs, JSON or database fields. The last step shows the `[outcome]`. Passing tests do not replace
   this. If a step fails, the phase fails and the technical checks wait.
2. **Technical checks**, once the path works: the ones the phase would get without MVP mode.
3. **The outcome in the code, always.** Point to what makes the `[outcome]` true.

When a person walks the path, give each step as `**Step N: [action]** — Expected: [what they see]`.
`yes`, `y`, `next` or an empty reply passes it. Anything else is an issue, and the walk stops there.

`PHASE/VERIFICATION.md` opens with this table, before the standard sections:

```markdown
## User Flow Coverage

User story: «As a new user, I want to register, so that I can see my dashboard.»

| Step | Expected | Evidence | Status |
|------|----------|----------|--------|
| Register | The form accepts name, email and password | src/app/register/page.tsx:12 | ✓ |
```
