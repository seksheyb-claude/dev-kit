---
name: spec-review-cpo
description: The scope gate. Reviews a spec for product value before any plan exists — is this the right problem, how much of it to build, what to defer — and records the decision on the spec. Use after `specify`, or when asked for a "CPO review", a "product review of the spec", "is this worth building" or a "scope call before we plan".
---

# Spec review: product and scope

Decide whether this spec solves the right problem at the right size. Review `docs/milestones/<M>/specs/<NNN>-<slug>/spec.md`: what and why, never how. Write no plan and no
code.

This is the only product and scope gate. The plan lenses check execution and do not reopen scope. **REVISE,
or any BLOCKER, stops the pipeline.**

Propose changes to scope; do not make them silently. Ask the operator about real choices. If nobody can
answer, use the defaults below, record each open choice as a finding marked `DECISION NEEDED`, and carry on.

## Pre-Review Context Gathering

Read the spec, `docs/global/project/constitution.md`, the other specs in `docs/milestones/*/specs/`, and the
recent git log. A conflict with a MUST principle is a BLOCKER.

If they exist, use `docs/milestones/<M>/research/MARKET.md` and the scored assumptions from
`assumption-mapping`, `ASSUMPTIONS.md` beside it, instead of researching again. Either input is a floor, not a ceiling. If a figure looks
old or something here contradicts it, say so and weigh it accordingly. In the premise verdict, name the source and
say whether you confirmed it or only carried it forward.

## Posture

Pick one, say why, and keep to it.

| Posture | Do | Default for |
|---|---|---|
| **SCOPE EXPANSION** | Describe the version that is ten times better for twice the effort, the ideal experience, and at least 5 small additions that users would love. Each is a proposal | a new product |
| **SELECTIVE EXPANSION** | Test the request as it stands, then offer possible additions one by one, neutrally, with effort and risk | a feature in an existing product |
| **HOLD SCOPE** | Test the request as it stands. Name what could be deferred without missing the goal | a request the operator already kept small |
| **SCOPE REDUCTION** | Find the least that gives a user the core result, and defer the rest | a request the operator called too ambitious |

## The premise

1. Is this the right problem? Would another framing give a much simpler or stronger solution?
2. What result do the user and the business get, and is this the most direct way to it?
3. What happens if we do nothing? Is the pain real or assumed?

Then give one verdict:

- **VALIDATED** or **REJECTED**, when the evidence supports it.
- **REFRAMED**, when a materially different framing has replaced the spec's own. Name the new one. If the
  only reason for the approach is that it is usual, or the premise barely survives the questions, use
  `references/first-principles.md` to look for one.
- **INSUFFICIENT EVIDENCE**, when nothing available answers the questions. Do not force a VALIDATED or
  REJECTED call. This is a finding, at least MAJOR, and not a pass.

## Alternatives

- **What exists.** For each part of the problem, what in this product or on the market already solves it?
  If the spec rebuilds something, why is that better than using or extending it?
- **Direction.** Where should this part of the product be in 12 months? Does the spec move towards that?
- **Framings.** Give 2 or 3 ways to frame the solution, without architecture: one minimal, one ideal. For
  each: a name, a summary, the effort as S, M, L or XL (never a time), and what it reuses. Recommend one. If only
  one is possible, say what ruled out the others.

## Priorities

- **User:** who exactly, what did they do before, and what evidence of the pain exists (feedback, analytics,
  tickets)? What job do they want done?
- **Metric:** the one number this should move, and how the spec will measure it. If none moves, why build it?
- **RICE** (reach x impact x confidence / effort) for items that compete. Flag any large item with little reach.
- **Kano:** which requirements are basic, which improve with more, which delight? Missing basics is a finding,
  and so is having nothing that delights.
- **Pillar:** if stories have `US-xxx` IDs, does this match what their pillar is for? Reducing or holding a
  pillar's main story is worth a finding.
- **Timing:** why now, and what do delay and shipping too early each cost?
- **Split:** if this is more than one release, can each milestone give users something they can see? "Backend
  first, screens later" is the wrong split. No milestone depends on a later one.

## Backlog Handoff

What this milestone will not ship leaves the spec's active scope and goes into
`docs/global/requirements/BACKLOG.md`, once the operator agrees. If nobody can answer, leave the spec as it
is and list the cuts as `DECISION NEEDED`. The next milestone starts from this file. Create it if it is
missing, under the headings Now, Next, Later, Icebox and Won't Do:

```markdown
### BL-<NNN>: [title]
- **Category:** Now / Next / Later / Icebox / Won't Do
- **From:** [spec.md path] — [the posture or split that produced it]
- **US-xxx / Pillar:** [the existing ID, never a new one for the same story]
- **Why deferred:** [cost, timing or dependency]
- **Date:** [today]
```

`BL-<NNN>` is one counter for the project; numbers are never reused. Only add entries. `backlog-grooming`
archives old ones.

## Verdict

| Severity | For |
|---|---|
| **BLOCKER** | The wrong problem, a premise that fails, or a conflict with a MUST principle |
| **MAJOR** | A real gap in priorities or alternatives that the spec can fix |
| **MINOR** | Polish |

Any BLOCKER makes the verdict REVISE, otherwise any MAJOR makes it APPROVE-WITH-CHANGES, otherwise APPROVE.
Completeness (0 to 10) says how well the scope is backed by evidence: 9 or 10 with a validated premise,
compared alternatives and scored priorities; 5 or 6 when the priorities are only opinion.

## Record

Append this section to the spec, because the verdict has to stay with it. Apart from agreed deferrals, change
nothing else there. Replace an earlier review section, so that only the current verdict stands.

```markdown
## CPO Review

**Posture:** EXPANSION / SELECTIVE EXPANSION / HOLD SCOPE / SCOPE REDUCTION — [why]
**Premise verdict:** VALIDATED / REFRAMED / REJECTED / INSUFFICIENT EVIDENCE — [why; for MARKET.md or
  assumption-mapping input, the source, and whether you confirmed it or are carrying it forward as-is]
**What already exists:** [what was considered, what is reused]
**Alternatives considered:** [the framings and the recommendation]
**Prioritization:** [RICE, Kano, the job, the metric]
**Milestone split:** [this milestone in one line; the rest as BL-xxx], or "N/A — ships as one release"
**NOT in scope:** [each deferred item with the reason and its BL-xxx]
**Completeness score (0-10):** [score] — [why]
**Findings:** [one line each, tagged BLOCKER / MAJOR / MINOR], or "None"
**Verdict:** APPROVE / APPROVE-WITH-CHANGES / REVISE — [why]

**LOCK:** This scope is binding. No later step reopens it unless the operator does.
```

On REVISE, leave the LOCK line out: the spec is fixed and reviewed again. So is a spec that changes after the
lock, for example because of the premortem.
