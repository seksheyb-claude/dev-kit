---
name: specify
description: Turn an idea, feature description or backlog item into a written, approved spec.md, through one interview that settles the problem, the premises, the approach and the requirements. Also runs a YC-style product diagnostic or a go/no-go validation before a spec. Use when the user says "write a spec", "specify this feature", "turn this idea into a spec", "clarify the spec", asks "is this worth building", wants office-hours pressure testing, or a milestone needs its requirements. Not for bug fixes, small changes, or work that already has an approved spec or plan.
---

# Specify

One interview, one output: an approved `spec.md` that someone new to the codebase can plan from
without asking again. It says what users need and why. How to build it belongs to the SDD and the plan.

## Intake

Every milestone enters the same way. Milestone 1 is not a special case.

| Milestone | Input |
|---|---|
| 1 | The operator's raw input |
| 2+ | The Now and Next items in `docs/global/requirements/BACKLOG.md`. An item keeps any `US-xxx` ID it has |

If they exist, also read `docs/global/project/PROJECT.md`, `docs/global/project/constitution.md` (the
spec must not conflict with it), and these seed files:

- `docs/state/intel/recovered-requirements.md`, recovered from legacy code
- `docs/state/intel/requirements.md` and `SYNTHESIS.md`, extracted from ingested documents

Seed files hold candidate requirements that nobody has confirmed. Interview against them; do not copy
them in. Raise a blocker or a competing variant from `SYNTHESIS.md` as a question.

Do not wait for, request, or write a PRD. That path is retired (`${CLAUDE_PLUGIN_ROOT}/references/doc-sitemap.md`). Read a
PRD-shaped file the operator hands you like any other description. With no input at all, ask what they
want built.

## Pick the entry

| The user brings | Start with |
|---|---|
| A feature, a change, or backlog items | The interview |
| A product or startup idea, before any code | `references/product-diagnostic.md`, then the interview |
| "Is this worth building?", or a go/no-go call before committing | `references/idea-validation.md`, then the interview if the idea survives |
| A written spec to clarify | `references/clarification-pass.md` |

Suggest a diagnostic or validation when the idea is new and has no evidence of demand. Run it only if
the user agrees.

## The interview

Match the depth to what is missing. A concrete description may need one message; a one-line idea needs
several rounds. Read the code, documents and recent commits first, and never ask what they answer.

- Ask related questions together, up to about five per message, the ones that could change the most
  first. Offer options with your recommendation where there are real choices.
- State your assumptions so the user can correct them. Do not guess silently on anything that changes
  scope, security or the user experience.
- If the user wants to move on, take defaults, record them under Assumptions, and continue.

**1. Scope.** If the request holds several independent subsystems, say so first. Agree on the pieces
and their order, then specify the first. Each piece gets its own spec.

**2. Problem.** Who is affected, what happens today (checked, not assumed), what should happen instead,
why now, and the measurable result that shows it worked.

**3. Premise check.** Do this on every path, before proposing an approach:

1. Is this the right problem? Would another framing give a much simpler solution?
2. What happens if we do nothing?
3. Which existing code or tool already solves part of it?
4. For a new app, CLI or library: how will users get it?

Write the premises as statements the user can agree or disagree with. If they disagree, revise and loop
back to the problem. Premises already agreed in a diagnostic or validation only need confirming. If
the framing is only convention ("we have always done it this way"), use the first-principles
method in `${CLAUDE_PLUGIN_ROOT}/skills/spec-review-cpo/references/first-principles.md`.

**4. Approach.** Where more than one approach is reasonable, give two or three, with trade-offs and
your recommendation. One is the smallest version that delivers the value. Skip this when there is only
one sensible way. Record the choice and the reason under Assumptions, in terms of behaviour; leave
components and data flow to the architecture step.

**5. Boundaries.** What is out of scope, which systems it touches, what must come first, and what the
user sees when input is empty, huge, duplicated, unauthorised or late. Cover security, privacy and
performance targets where they apply. "Fast" is not a target; a number is.

## Write the spec

**Path:** `docs/milestones/<M>/specs/<NNN>-<slug>/spec.md`. `<NNN>` is the next free three-digit number
in that `specs/` folder and `<slug>` is two to four words, such as `user-auth`. Copy `spec-template.md`
from this skill's folder and keep its section order and headings. Write one spec per run.

**Story IDs.** `docs/global/requirements/stories/INDEX.md` owns the `US-xxx` counter for the life of
the project.

- If it is missing, create it from `story-bank-index-template.md`. If specs already exist, start the
  counter one above the highest `US-` number in them, and tell the user, because the ID of a deleted
  spec could be issued again.
- Otherwise take IDs from `**Next US number:**` and write the new value back in the same edit. Never
  work the counter out from the specs: a deleted spec would take its number with it.
- IDs are never renumbered or reused. List dropped ones under `## Retired IDs`.

**Story bank.** A story belongs to one pillar, and a pillar to a theme. A pillar is something a user can
now do, not a layer (`${CLAUDE_PLUGIN_ROOT}/references/vertical-slice.md`). Write the story in
`docs/global/requirements/stories/<theme>/<pillar>.md`, from `story-bank-pillar-template.md`, add the
pillar to INDEX.md, and fill `**Pillar**:` in the spec. If the two differ, the pillar file wins. A
project with one spec and no second theme may keep only INDEX.md and leave the field out.

**Requirements**

- `FR-xxx` for functional and `NFR-xxx` for non-functional requirements, `SC-xxx` for success criteria.
  Each can be tested.
- A requirement that depends on a trigger or state uses EARS form (`references/ears-syntax.md`). Plain
  `MUST` is fine for the rest.
- Stories have a priority, stand alone as a testable slice, and have Given/When/Then scenarios.
- Success criteria are measurable and name no technology.
- Each failure mode has a row in the Error Handling table.
- Mark an open point `[NEEDS CLARIFICATION: question]` only when it changes scope, security or the user
  experience and has no sensible default. Three at most.
- No task list or implementation checklist. That is the plan's job.
- Length follows the work. State each rule once: a scenario does not repeat its requirement, and an edge case that
  has an Error Handling row needs no second entry. Leave out a story's optional fields when they add nothing.

## Readiness check

The scope gate reviews only a spec that has passed this check.

1. Write `checklists/requirements.md` beside the spec, one checkbox per item, ticked only when true:

   ```markdown
   - [ ] No implementation details (languages, frameworks, APIs)
   - [ ] Mandatory sections complete; no section contradicts another
   - [ ] Every requirement is testable; conditional ones use EARS form
   - [ ] Every functional requirement has an acceptance scenario or criterion
   - [ ] Success criteria are measurable and name no technology
   - [ ] Edge cases have an Error Handling entry
   - [ ] Scope, dependencies and assumptions are stated
   - [ ] No [NEEDS CLARIFICATION] markers remain
   ```

2. Fix what fails and check again. An item you cannot fix stays unticked, with the reason beside it.
3. Run `references/clarification-pass.md`. It looks for ambiguity that a complete-looking spec still
   hides, and settles any marker that is left. The user may skip it; say that this raises the risk of
   rework, and list what stays open.

## Approval

Give the user the spec's path, any unticked item, what the clarification changed, and what is still
open. Ask them to review it. A written spec is not an approved one: wait for their answer, make the
changes they ask for, and repeat the checks those changes touch.

Once they approve, set the spec's `**Status**` to `Approved`. `spec-review-cpo` is next. If nobody is
there to answer, leave the status at `Draft` and stop.
