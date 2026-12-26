# Roadmap Template

Template for `docs/milestones/<M>/ROADMAP.md`.

## Initial Roadmap (v1.0 Greenfield)

```markdown
# Roadmap: [Project Name]

## Overview

[One paragraph describing the journey from start to finish]

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

- [ ] **Phase 1: [Name]** - [One-line description]
- [ ] **Phase 2: [Name]** - [One-line description]

## Phase Details

### Phase 1: [Name]
**Goal:** [What this phase delivers]
**Depends on:** Nothing (first phase)
**Risk:** [small | normal | high] — [reason]
**Requirements:** [REQ-01, REQ-02, REQ-03]  <!-- brackets optional, parser handles both formats -->
**Success Criteria:** (what must be TRUE)
  1. [Observable behavior from user perspective]
  2. [Observable behavior from user perspective]
  3. [Observable behavior from user perspective]
**Plans:** [Number of plans, e.g., "3 plans" or "TBD"]

Plans:
- [ ] 01-01: [Brief description of first plan]
- [ ] 01-02: [Brief description of second plan]
- [ ] 01-03: [Brief description of third plan]

### Phase 2: [Name]
**Goal:** [What this phase delivers]
**Depends on:** Phase 1
**Risk:** [small | normal | high] — [reason]
**Requirements:** [REQ-04, REQ-05]
**Success Criteria:** (what must be TRUE)
  1. [Observable behavior from user perspective]
  2. [Observable behavior from user perspective]
**Plans:** [Number of plans]

Plans:
- [ ] 02-01: [Brief description]
- [ ] 02-02: [Brief description]

### Phase 2.1: Critical Fix (INSERTED)
**Goal:** [Urgent work inserted between phases]
**Depends on:** Phase 2
**Risk:** [small | normal | high] — [reason]
**Success Criteria:** (what must be TRUE)
  1. [What the fix achieves]
**Plans:** 1 plan

Plans:
- [ ] 02.1-01: [Description]

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 2.1 → 3

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. [Name] | 0/3 | Not started | - |
| 2. [Name] | 0/2 | Not started | - |
```

<guidelines>
**Initial planning (v1.0):**
- As few phases as the work allows. Each phase costs a plan, a review and a verification, so a phase has to earn them
- Start from the slices the operator set in the spec, such as its priorities, or else from what a user would try or
  judge on its own. Each is one phase
- Split one only when the operator would want to use or correct the first part before the rest is built, or when the
  second part cannot be planned until the first exists. A plan can hold several tracks, so size alone or a separate
  page is no reason
- Merge a phase that is only a small addition to the pages of its neighbour
- Phases can have 1+ plans
- Plans use naming: {phase}-{plan}-PLAN.md (e.g., 01-02-PLAN.md)
- No time estimates (this isn't enterprise PM)
- The step that ends a phase updates the Progress table
- Plan count can be "TBD" initially, refined during planning

**Risk:** one level per phase, never the bracketed list; the pipeline parses this line.
- `high`: authentication, payments, data migration, secrets, new architecture, or hard to undo. Name the reason that
  applies. New architecture changes how a working system is built, or rests on something unproven; the first code of
  a new app on its approved design is neither. A data migration, or work that is hard to undo, touches data or
  users that exist by then
- `small`: a few files, no sensitive path, easy to undo
- `normal`: everything else

**Both phase forms are required:** the checklist under `## Phases` and a `### Phase N: Name` section
under `## Phase Details`. Phase lookups read the headings, not the checklist.

**UI hint:** when a phase builds user interface (screen, page, form, component, layout, styling,
navigation), add `**UI hint:** yes` after `**Plans**`. Leave the line out otherwise; never write `no`.

**Mode:** add `**Mode:** mvp` to a phase only when the operator asks for MVP mode. Its goal is then a
user story: `As a [role], I want to [capability], so that [outcome].`

**Success criteria:**
- 2-5 observable behaviors per phase (from user's perspective)
- Cross-checked against requirements during roadmap creation
- Flow downstream to `must_haves` in plan-phase
- Verified by verify-phase after execution
- Format: "User can [action]" or "[Thing] works/exists"
</guidelines>

<status_values>
- `Not started` - Haven't begun
- `In progress` - Currently working
- `Complete` - Done (add completion date)
- `Deferred` - Pushed to later (with reason)
</status_values>

## Later milestones

Each milestone owns `docs/milestones/<M>/ROADMAP.md`, in the format above, covering only its own
phases. Title it `# Roadmap: [Project Name] — v1.1 [Name]`. Phase numbering restarts at 1; earlier
roadmaps stay where they are, and nothing is copied forward. `REQUIREMENTS.md` and
`RETROSPECTIVE.md` are also one per milestone, beside it. `US-xxx` IDs never restart.
