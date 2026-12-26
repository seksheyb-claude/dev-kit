---
name: constitution
description: Create or amend the project constitution, the short list of binding rules that every later step checks against. Use when the user says "create a constitution", "project principles", "update the constitution", "set project ground rules" or "governance rules", or when a project starts without one.
---

# Constitution

Write or amend `docs/global/project/constitution.md`, the only path that other skills read. It holds
engineering and governance rules that a review can check. A plan that breaks a MUST in it is CRITICAL and
stops the plan gate, so write down only what the operator really wants enforced.

How the product should behave when a choice is open goes in "Product principles" in
`docs/global/project/PROJECT.md`, not here.

## Where the values come from

Copy `constitution-template.md` from this skill's folder if the project has no constitution. Then:

| Situation | Do |
|---|---|
| **Amending:** the file exists and is mostly filled | Make the change the user asked for. Offer to settle slots that still hold their token. No interview |
| **Brownfield:** two or more real sources | Infer the rules, then confirm them with three questions at most |
| **Greenfield:** fewer than two | Run the elicitation pass |

A file whose tokens are mostly unreplaced counts as new. A source counts when it has real content: the README's
goals or values, architecture notes and ADRs, `CONTRIBUTING.md`, working code, tests with CI and lint
settings, or what the user has already said.

## Greenfield Elicitation Pass

- Read `constitution-template.md` and list its `[ALL_CAPS]` slots. If they differ from the table, the template
  wins.
- Ask a maximum of 7 questions, one at a time, with options where you can offer them and your
  recommendation first. Skip what is already answered, and stop when each slot is covered.

| Slot | Ask |
|---|---|
| `[PRINCIPLE_N_NAME]`, `[PRINCIPLE_N_DESCRIPTION]` | One question for all: which engineering rules are not negotiable? Offer a set to choose from: test-first, simplicity, observability, stable contracts, security by default. The number of principles is up to the user |
| `[SECTION_2_NAME]`, `[SECTION_2_CONTENT]` | Hard limits: stack, compliance, performance, where it is deployed |
| `[DOCUMENTATION_STANDARD]` | Always ask. Which docstring format per language, what must be documented, which paths are left out? Offer Google style for Python and TSDoc for TypeScript. `code-documenter` reads this slot; without it, it copies whatever style the code has |
| `[SECTION_3_NAME]`, `[SECTION_3_CONTENT]` | What must happen before code lands: review, tests, whether CI runs them on every PR, approval to deploy |
| `[GOVERNANCE_RULES]` | How it is amended, versioned and checked. Propose the usual rules and ask for a yes |
| `[PROJECT_NAME]`, `[RATIFICATION_DATE]` | Do not spend a question. Use the repo's name and today's date, and mention them |

### When no human is available to answer

This includes a run without an interactive channel and a question that gets no answer. Do not stall, and
do not invent principles: a made-up rule is enforced as strictly as a real one.

1. Fill only what a source really answers.
2. Leave every other token in place, unreplaced. That is how other skills see that a slot is undecided. Do not
   write "none" or "TBD".
3. Add one line for each to the Sync Impact Report, such as
   `TODO(DOCUMENTATION_STANDARD): deferred, nobody available to decide`.
4. Set the version to `0.1.0`, and say in your summary which slots are open.

An unfilled constitution is not fatal to later steps: they skip the slot and note it.

## Writing it

- Keep the template's headings and their levels. `### Documentation Standard` must stay word for word, though the
  section may move.
- Each principle has a short name and rules that can be tested, with MUST or SHOULD. Add the reason if it is not
  obvious.
- No unexplained token may remain. One with a `TODO(...)` line is explained. A date nobody knows also gets a
  `TODO(<FIELD_NAME>)` line.
- Dates are `YYYY-MM-DD`. A complete first version is `1.0.0`. After that: MAJOR removes or redefines a
  principle, MINOR adds one or widens it, PATCH only clarifies. An amendment changes the amended date and keeps
  the ratified one.
- When a principle changes, find the project files that repeat it, such as `CLAUDE.md`, the README and
  `docs/global/`, and update them.

Put a Sync Impact Report in an HTML comment at the top of the file, replacing the old one: the version change,
the principles added, changed and removed, the files updated or still to update, and the `TODO` lines.

## Finish

Tell the user the new version and why, the files that still need attention, and any open slots. `specify` is
the usual next step.
