---
name: sdd-review-cto
description: The architecture gate. Reviews the SDD and its ADRs before the roadmap — does the design meet the requirements, is it simple enough, what breaks first, what is hard to undo — and records the decision on the SDD. Use after `architecture-designer`, or when asked for a "CTO review", an "architecture review", "is this design sound" or "review the SDD before we plan".
---

# SDD review: architecture

Decide whether this design is sound to build on, before a roadmap and plans depend on it. Review
`docs/global/architecture/SDD.md` and the ADRs in `docs/global/architecture/adr/` against the milestone's spec.
Write no plan and no code.

This is the only architecture gate, and it runs once per milestone. **UNSOUND, or any BLOCKER, stops the
pipeline.** Product value and scope were settled by `spec-review-cpo`. Plans are reviewed later.

Propose changes; do not make them silently. Ask the operator about real choices, with your recommendation, and never about
one that the SDD already records as answered or assumed, unless the assumption looks wrong. If nobody can answer, use
the defaults below, record each open choice as a finding marked `DECISION NEEDED`, and carry on.

**Security.** Note concerns about the security architecture and leave the depth to `cso`, which audits
existing code once per repo and the milestone's changes at the final gate. Read the latest report in
`docs/milestones/<M>/reports/security/`, if there is one. Do not build a threat model here.

## Posture

Pick one, say why, and keep to it.

| Posture | Do | Default when |
|---|---|---|
| **SOUNDNESS HOLD** | Keep the design and test it hard | it came through `architecture-designer` without open problems |
| **SIMPLIFY** | Find the smaller, proven design that meets the same requirements | it adds more than 2 services or more than 3 pieces of infrastructure |
| **RE-ARCHITECT** | Say what to scrap and show the replacement | its core pattern does not fit the problem or cannot meet a stated requirement |
| **DE-RISK** | Keep the shape; attack the unproven parts with a spike, a fallback or a way back | a critical path rests on new or untested technology |

## Questions

1. **Requirements.** Which part of the design meets each hard requirement: latency, scale, availability,
   where data lives? One that nothing meets is a BLOCKER.
2. **What exists.** Which existing system, service or platform feature already does part of this? Rebuilding
   it needs a reason.
3. **Innovation tokens.** A project can afford about three departures from proven technology. List each one.
   Does a requirement earn it? Consider maturity, what the team knows, licence, cost and the way out.
4. **Smallest design.** What is the least that meets the requirements? What does this add, and is that needed
   now?
5. **Fit.** Does the shape (monolith, services, events and so on) suit the people who will run it? One
   person with Claude should not run a design made for 20 teams.
6. **Load.** What breaks first at 10 times the load, and at 100? Is that handled or assumed away?
7. **Failure.** For each new component, what is the worst case, and what else does it take down?
8. **Data.** Do the model and its consistency fit the domain? Can a migration and a backfill be done safely?
9. **Ways back.** Which decisions are hard to undo? Spend the most time there. A change that needs everything
   to switch at once is a warning sign.
10. **Debt.** What debt does the design start with, and was it chosen on purpose?

## The ADRs

Each ADR needs its context, at least one real alternative with the reason it lost, the costs as well as the
benefits, whether the decision can be undone, and what it makes harder later. Report:

- a decision that is costly to reverse or was contested, with no ADR; for any other, a reason in the SDD is enough
- an ADR for a choice that is neither
- an ADR without alternatives or costs
- two ADRs that contradict each other
- an ADR whose only reason is "that is the standard stack"

## Verdict

| Severity | For |
|---|---|
| **BLOCKER** | A hard requirement that is not met; a wrong foundation; a decision that cannot be undone, made without looking at alternatives |
| **MAJOR** | A real gap in an ADR, a technology choice or scaling that the SDD can fix |
| **MINOR** | Polish and documentation |

Any BLOCKER makes the verdict UNSOUND, otherwise any MAJOR makes it SOUND-WITH-CHANGES, otherwise SOUND.

## Record

Append this section to `docs/global/architecture/SDD.md` and change nothing else there. Replace an earlier
review section, so that only the current verdict stands.

```markdown
## CTO Review

**Posture:** SOUNDNESS HOLD / SIMPLIFY / RE-ARCHITECT / DE-RISK — [why]
**Soundness verdict:** SOUND / SOUND-WITH-CHANGES / UNSOUND — [why]
**Innovation tokens spent:** [each departure and whether it is earned]
**ADR gaps:** [decisions without an ADR; ADRs without alternatives or costs]
**Unmet requirements:** [each one is a BLOCKER], or "none"
**Scalability posture:** [what breaks first at 10x and 100x, and whether the design handles it]
**Technical-debt trajectory:** [the debt it starts with, chosen or not]
**Reversibility:** [the decisions that are hard to undo, and why they are right]
**Deferred to `cso`:** [security concerns]
**Other findings:** [any other finding tagged BLOCKER / MAJOR / MINOR, and each `DECISION NEEDED`], or "none"

**LOCK:** This design is binding. The roadmap and the plans build on it, and a plan that departs from it is a
finding. No later step reopens it unless the operator does.
```

On UNSOUND, leave the LOCK line out: the design is fixed and reviewed again.
