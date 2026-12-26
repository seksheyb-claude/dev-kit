---
name: design-html
description: >
  Design finalization: turns an approved design (mockup image, DESIGN.md tokens, a plan, or a
  description) into a production-quality Claude Design screen with real content, responsive
  behavior, dark mode and a refinement loop. Use when asked to "finalize this design", "turn this
  into HTML", "build me a page", "implement this design", "code the mockup", or after a
  design-consultation session.
---

# Design HTML

One screen per invocation, built in Claude Design as `.dc.html`. There is no local-file fallback:
without `mcp__claude-design__*` tools, stop and say Claude Design is required.

Taste rules: `${CLAUDE_PLUGIN_ROOT}/references/design-taste.md`. Claude Design rules:
`${CLAUDE_PLUGIN_ROOT}/references/claude-design-mcp-protocol.md`.

## Step 0: Inputs and binding

Find the source, in this order: an approved mockup image; a plan or spec; else ask what they want. Get
a screen name. `.claude/design/screens.json` maps screen names to Claude Design project ids (the
screen itself lives only in Claude Design); if the name is there, ask whether to evolve it, keeping
edits made live in the editor, or start fresh.

From `docs/global/design/DESIGN.md`:

- `claude_design_system_id`: read it, never resolve it. If the file or the id is missing, stop and
  tell the user to run `design-consultation` first. Do not call `list_design_systems` or ask which
  system applies.
- `claude_design_project_id` is design-consultation's preview project. Do not build screens into it.

Ask the protocol's model question once; use that model for every dispatch in this invocation.

## Steps 1-2: Spec

Write an implementation spec: colors, fonts and weights, spacing, components, layout approach for this
kind of screen, and the real content. `DESIGN.md` tokens override values read off a mockup. Never
placeholder text.

## Step 3: Generate

Always dispatch with the Agent tool at the chosen model, with one self-contained prompt:

- the implementation spec
- the system id, and the screen's existing project id or `create_project(design_system_id: ...)`
- follow Claude Design's own workflow (`get_claude_design_prompt`): use the system's templates and
  resources first (`copy_files`, not recreation), `create_support_js` per directory, then its verify
  loop (render, gate, `design-verifier`, act)
- offer the `?embed=1` live preview link once the project exists
- semantic structure, focus states, deliberate behavior at each breakpoint, `prefers-color-scheme` and
  `prefers-reduced-motion`; the generic patterns from design-taste are excluded
- report exactly `project_id`, `paths`, `open_url` (never `serve_url`), `model_used`

With an approved mockup, fidelity beats code elegance: match it, even with a fixed width.

### Batch mode (initial builds only)

For several pages at once, do Steps 0-2 for every page yourself and render each full Step 3 prompt.
One page is a plain Agent call. **2 or more** pages must go through the workflow:

```
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/design-batch.workflow.mjs", args: {
  pages: [{ name: "landing-page", prompt: "<Step 3 prompt>" }, ...],
  operatorModel: "<the model chosen at Step 0, or \"sonnet\">" } })
```

`dev-kit-core-root` prints `<dev-kit-core>`. Model and effort: agent defaults, adjusted for this
phase's risk per ${CLAUDE_PLUGIN_ROOT}/references/model-routing.md. The operator's Step-0 model
(`operatorModel`) wins.

Page builders do not run Step 4 and never touch `screens.json`; you update it yourself from
`results[]`, one writer. Re-dispatch anything in `dropped[]`, or resume with `resumeFromRunId`. Then
refine one page at a time.

## Step 4: Check and refine

Before passing the report on, `list_files` the project: a claimed path that is missing means
re-dispatch. Give the user only an `open_url`; if you got a `serve_url`, fetch the right link with
`get_project`. A missing or wrong `model_used` also means re-dispatch. Do not add a separate
screenshot pass over Claude Design's verify loop.

Then loop: share `open_url` (and the mockup, for comparison), ask what to change, and dispatch a fresh
Agent at the same model to make targeted `write_files` edits (read the current content and etag, pass
`if_match`, never regenerate the whole file, someone may be editing live) and re-verify. After 10
rounds, ask whether to continue.

## Step 5: Save

- `write_files` a `finalized.json` to the project: source, mode, screen name, project id, system id,
  paths, rounds, date, model.
- Upsert the screen name and project id into `.claude/design/screens.json`.
- To copy the screen into the codebase, run `design-handoff` first, then translate the `.dc.html`
  (`read_file`) into the project's framework against that sheet. The Claude Design project stays the
  source of truth.
