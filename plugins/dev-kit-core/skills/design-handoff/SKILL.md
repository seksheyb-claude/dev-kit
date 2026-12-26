---
name: design-handoff
description: >
  Translates a project's DESIGN.md (and UI-SPEC, if present) into a hex and typography
  quick-reference with component prompts, for whoever writes the actual codebase. Use when a
  design-html screen is about to be copied into the codebase — "hand off this design to the
  codebase", "translate DESIGN.md for [React/Vue/...]", "prep build instructions for the frontend",
  "replicate this look outside Claude Design".
---

# Design Handoff

Work inside Claude Design gets the bound system's context automatically. Whoever writes the codebase (a
lane skill, a developer agent, a person) does not, and may have no Claude Design access. Give them one
file that loses no color, type, layout or elevation rule. Run it when a screen is about to be
translated, not earlier.

## Sources

- `docs/global/design/DESIGN.md`. Without it, stop and suggest `design-consultation`; do not invent a
  system.
- The phase's `UI-SPEC.md` (`docs/milestones/<M>/phases/<NN>-<slug>/UI-SPEC.md`), if present.
- For a specific screen, its built `.dc.html` (`read_file`; project id in
  `.claude/design/screens.json`), so the instructions match what was built.

## The sheet

Save it to `docs/global/design/handoffs/<name>.md` (project or screen name). Cover:

- **Theme:** mood, density, signature details, so the numbers keep their feel
- **Colors:** a table of name, hex, role, with hover and active
- **Typography:** a table of role, font, weight, size, line height
- **Components:** buttons, cards, inputs, navigation, badges, per state
- **Layout:** spacing scale, grid, max widths, radius scale
- **Elevation:** shadow values and levels
- **Responsiveness:** breakpoints and what changes
- **Do's and don'ts** from the source
- **Component prompts:** 3-5 ready to paste, with values filled in
- **Gaps:** what the source did not specify, each with a default marked as your recommendation

You are translating: change no value and guess none; a missing section is a listed gap.

If `DESIGN.md` has a `claude_design_project_id` and the Claude Design tools are available, also
`write_files` a copy there for the record.

Report what was extracted, where it was saved, and the gaps.
