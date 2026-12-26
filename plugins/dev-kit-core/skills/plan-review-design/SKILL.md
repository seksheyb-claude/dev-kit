---
name: plan-review-design
description: Designer's-eye plan review. Rates a plan's design completeness 0-10 across 7 passes — information architecture, interaction states, user journey, AI-slop risk, design system alignment, responsive/accessibility, unresolved decisions — and writes the missing design decisions as plan additions before implementation. Use when reviewing a plan with any UI scope — directly or via the plan-reviewer agent with lens=design.
---

# Plan Review — Design Lens

Find the design decisions a plan is missing and write them as concrete plan additions, so the builder
does not have to guess. Review only: no code changes. The milestone design review later checks the
shipped UI against what you record.

When run by an agent, do not pause for approval. Record each gap as a finding with a recommended fix,
and tag a genuine taste choice between two defensible directions `DECISION NEEDED`.

**Scope gate:** with no new or changed screens, user-facing interaction, frontend framework or design
system change, report "This plan has no UI scope; design review not applicable", verdict APPROVE,
completeness N/A, and stop.

## Before the passes

Read the plan, `CLAUDE.md`, `${CLAUDE_PLUGIN_ROOT}/references/design-taste.md`,
`docs/global/design/DESIGN.md` (every decision is calibrated against it; if it is missing, say so and
recommend creating one), the phase's `UI-SPEC.md`, and design items in
`docs/global/requirements/TODOS.md`. Note the existing components and patterns the plan should reuse.
Areas an earlier design review flagged get a harder look.

Rate the plan's design completeness 0-10 with a reason, say what a 10 looks like for this plan, and
name the biggest gaps.

## The 7 passes

For each: rate 0-10, say what a 10 would need for this product, write the additions, re-rate. Run every
pass; one with nothing to report says "No issues found".

1. **Information architecture.** What the user sees first, second, third. Add the hierarchy, with an
   ASCII diagram of screen structure and navigation.
2. **Interaction states.** Add the table, describing what the user sees:

   | Feature | Loading | Empty | Error | Success | Partial |
   |---|---|---|---|---|---|

3. **User journey.** Add a storyboard, covering first impression, use and recovery:

   | Step | User does | User feels | What in the plan supports it |
   |---|---|---|---|

4. **AI-slop risk.** Classify the surface and apply its rules, the hard rejection criteria, the litmus
   checks and the generic patterns from design-taste. Replace vague descriptions with decisions:
   what makes this hero, card list or dashboard belong to this product?
5. **Design system alignment.** Annotate the plan with tokens and components. Does each new component
   fit the existing vocabulary?
6. **Responsive and accessibility.** A layout per viewport, keyboard navigation, landmarks, target
   sizes, contrast.
7. **Unresolved decisions.** Each ambiguity with what happens if deferred ("engineer ships 'No items
   found.'"), a recommendation, why, and the alternatives.

## Required Outputs

* **"NOT in scope"** — design decisions considered and deferred, one line of rationale each.
* **"What already exists"** — design system, patterns and components to reuse.
* **Design debt items** — missing accessibility, unresolved responsive behavior, deferred empty states;
  each with What / Why / Pros / Cons / Context / Depends-on-or-blocked-by / Severity (BLOCKER/MAJOR/MINOR, per the Lens Verdict mapping below).
* **Unresolved decisions** — from pass 7, with consequences. Each is `DECISION NEEDED` and counts as MAJOR per the Lens Verdict mapping below.

## Completion Summary

A table: the initial rating and focus areas; each pass's score before and after its fixes; decisions
resolved and deferred; the overall design score before and after.

## Lens Verdict

* **Completeness score (0-10):** the overall design score, your weighted judgment across the passes
  with the proposed fixes counted.
* **BLOCKER:** a hard rejection criterion, or a core screen with no states or hierarchy, so it cannot
  be built intentionally → REVISE. **MAJOR:** a pass below 6 with concrete missing decisions →
  APPROVE-WITH-CHANGES. **MINOR:** polish, one missing state, a deferred accessibility detail.
* **Verdict:** APPROVE / APPROVE-WITH-CHANGES / REVISE.
