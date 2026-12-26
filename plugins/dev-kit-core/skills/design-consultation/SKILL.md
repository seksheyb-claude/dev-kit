---
name: design-consultation
description: >
  Design consultation: understands the product, proposes one coherent design system, previews it
  in Claude Design and writes DESIGN.md, the project's design source of truth. Has a "Variant
  shotgun" mode for comparing competing visual directions. Use when asked for a "design system",
  "brand guidelines", "create DESIGN.md", "explore design directions", or when starting a new
  project's UI with no existing design system.
---

# Design Consultation

Propose a whole system and explain it; do not present a menu. Every recommendation has a reason,
incoherent overrides get a nudge, and the user's final choice stands.

Taste rules, patterns to avoid and banned fonts: `${CLAUDE_PLUGIN_ROOT}/references/design-taste.md`.
Claude Design rules: `${CLAUDE_PLUGIN_ROOT}/references/claude-design-mcp-protocol.md`.

## Phase 0: Checks

- If `docs/global/design/DESIGN.md` exists, read it. Called with a system id, bind that id to it. If it has
  neither a `claude_design_system_id` nor `<!-- claude_design: none -->`, ask first: bind a system, or keep
  this file and work without Claude Design. For the second, add that comment under the title and end here.
  Otherwise ask: update, start fresh or cancel. A
  `claude_design_project_id` comment in it is this project's preview project: reuse it. It is not the
  design-system id.
- Without `mcp__claude-design__*` tools, say so and offer the choice in one message: connect Claude Design and
  run this again, or work without it. For the second, do Phases 1, 3 and 4 in this conversation, skip the
  binding and the preview, and write DESIGN.md in this same run with `<!-- claude_design: none -->` under the title.
- **Resolve the design system binding,** which only this skill does: use a stored
  `claude_design_system_id`, else call `list_design_systems` and ask which applies, if any.
- Read the README, package manifest and source folders for product context. With none, ask the user to
  describe the product first.

**A system is bound:** it is the confirmed visual direction. Ask no aesthetic, color, type or mood
questions. Ask only what the product is, who it is for and what kind of project it is, then go to
Phase 5.

**No system fits, or the user wants fresh direction:** run Phases 1-6.

## Phase 1: Context

One question, pre-filled from the codebase: what the product is, who it is for, its space, its project
type, and whether to research how top products there look. Then ask for the one thing someone should
remember after first seeing it, and make every later decision serve that. Treat preferences the user
has stated before as taste; say so when you depart from them.

## Phase 2: Research (if the user wants it)

Look at what comparable products actually use (screenshot a few if a browser is available). Report what
they all share, what users will expect, and where this product has a reason to break from it.

## Phase 3: Proposal

One package: aesthetic, decoration level, layout, color with hex values, typography with a role for
each font, spacing base and density, motion, and why they reinforce each other. Then split it:

- **Safe choices:** 2-3 category conventions worth keeping.
- **Risks:** at least 2 departures, each with what it gains and what it costs.

Vary light or dark, fonts and direction between proposals for the same project. Offer: generate the
preview, adjust a section, wilder risks, a new direction, skip the preview, or Variant shotgun.

## Phase 4: Adjustments

Work only on the section the user names, then re-check that the system still coheres.

## Phase 5: Preview (on by default)

Follow the protocol in full: ask which model, then dispatch generation through the Agent tool at that
model, with one self-contained prompt:

- Reuse `claude_design_project_id` if present, else `create_project` (with the `design_system_id` when
  bound). Keep the returned id for Phase 6.
- When bound: load the system with `get_claude_design_prompt`, `list_files` for its templates,
  `copy_files` the ones needed, and build from its tokens without inventing new ones.
- Write `.dc.html` (`create_support_js` once per directory), `write_files`, `render_preview`, run
  Claude Design's own verify loop, and report `open_url`, never `serve_url`.
- The preview shows the product's name and domain content, loads the fonts, has a type specimen and a
  color section with contrast pairs and sample components, 2-3 realistic screens for the project type,
  a light/dark toggle, and works at any width.
- Include the generic patterns and banned fonts from design-taste, and have it regenerate anything a
  designer would be embarrassed to sign.

If the user skips the preview, go to Phase 6.

## Variant shotgun

When the user wants competing directions side by side ("show me options", "I don't like how this
looks"), follow [references/variant-shotgun.md](references/variant-shotgun.md). It replaces Phases 3-5
or runs inside Phase 5, and it applies even with a bound system.

## Phase 6: Write DESIGN.md

Before writing, list the decisions, marking any the user never confirmed, and ask: ship, change or
start over. Then write `docs/global/design/DESIGN.md` from
[references/design-md-template.md](references/design-md-template.md).

**When bound,** summarize the system's real tokens (`get_claude_design_prompt`, `list_files`,
`read_file`); the file is a local copy, not a second source of truth.

**When working without Claude Design,** add no prompt and no id; the comment settles the step.

**When not bound yet,** follow the protocol's "Manual design-system creation": show the paste-ready prompt,
save it to `docs/state/tmp/claude-design-system-prompt.md`, and do not wait for it.

Append to `CLAUDE.md`, creating it if missing:

```markdown
## Design System
Always read docs/global/design/DESIGN.md before making any visual or UI decisions.
All font choices, colors, spacing, and aesthetic direction are defined there.
Do not deviate without explicit user approval.
In QA mode, flag any code that doesn't match DESIGN.md.
```

Then report where things stand: if `claude_design_system_id` is bound, the system is ready for
downstream implementation. If the file says `claude_design: none`, it is ready too, without a preview. Otherwise say that tooling which requires a bound system can't proceed yet,
and that the user should create it in Claude Design and run design-consultation again with its id.
