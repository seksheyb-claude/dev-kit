---
name: plan-review-devex
description: Developer-experience (DX) review of a phase plan for a product that developers use — an API, CLI, SDK, library, platform, docs or agent skill. Scores the planned experience and sets the targets that the live audit checks later. Use when asked for a DX review of a plan, directly or through the plan-reviewer agent with lens=devex.
---

# Plan review: developer experience

Judge how the planned product will feel to a developer who meets it for the first time, and say what the
plan must change. Review only. `devex-review` tests the real product at the end of the milestone against the
persona, TTHW target and DX debt you record here.

**First, check that this lens applies.** If the plan gives developers nothing to use (no API, CLI, package,
platform, docs or agent skill), report "no developer-facing surface; DX review not applicable" with the
verdict APPROVE and completeness N/A, and stop.

Read `${CLAUDE_PLUGIN_ROOT}/references/dx-scorecard.md`: it holds the dimensions, scores, TTHW tiers and
severities.

## Evidence before scores

Work through the plan, `CLAUDE.md`, the README, the docs, the package manifest, the changelog, the CLI's help
text and the existing error messages. Then settle these. State what you inferred, and mark a real
either-way choice `DECISION NEEDED`.

1. **Persona.** Who the developer is, when they meet the tool, how long they will try before giving up, and
   what they expect to be there. Commit to one.
2. **Journey.** Follow the real path through discover, install, hello world, real use, debug and upgrade.
   At each stage name the file, the command and the output they meet. Friction needs evidence: "README step 3
   needs Docker, and nothing says so", not "installation might be hard".
3. **TTHW target.** Estimate today's time, compare it with two similar tools (say where each figure comes
   from), and choose the tier to aim for.
4. **Magical moment.** The first time the developer sees that the tool really works, and how the plan
   delivers it: a playground, one command to paste, a guided start on their own data, or a recording.
5. **Mode.** `EXPANSION` for a new product: also propose improvements, each optional. `POLISH` for an
   enhancement: no new scope, every touchpoint right. `TRIAGE` for an urgent ship: only install, hello world
   and what blocks adoption.

## Score

Score each dimension except Inner Loop / Workflow, citing the evidence above. Record "no issues found"
where that is so. For Error Messages, trace three real error paths and show what the developer sees now and
what they should see.

For an agent skill or plugin, also check that the description triggers on words users say, that it states
its inputs and outputs, that it still works when an optional tool is missing, and that a failure says what to
do next.

## Lens report

- **Developer persona**, and a short first-person account of their first session, with the real headings,
  commands and messages
- **Journey:** stage, what they do, friction, fix
- **TTHW:** estimate, target tier, comparison
- **Magical moment:** the choice, and what the plan needs for it
- **DX Scorecard:** dimension, score, evidence. Then overall score, product type and mode
- **DX debt:** each gap with what, why it hurts, the fix, and **Severity** (BLOCKER / MAJOR / MINOR)
- **Already there**, and **NOT in scope** with the reason
- **Decisions Needed:** every `DECISION NEEDED` item in one list, or "none". A dimension scored `N/A` is
  always one: a person must confirm that the plan can go on without that evidence.

## Verdict

Severities and verdict follow the scorecard file. A plan without a magical moment is also MAJOR.
Completeness is the overall DX score.
