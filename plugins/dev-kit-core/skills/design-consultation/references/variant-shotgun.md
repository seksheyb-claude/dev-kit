# Variant shotgun

Competing full directions, side by side. With a bound design system, the user asking for options is the
exception to "no aesthetic questions": go ahead, and say the variants explore beyond the system.

1. **Context.** Who the screen is for, the job, what exists in the code, how users arrive and leave,
   edge cases. Pre-fill from the codebase and DESIGN.md (follow it unless the user says otherwise). Ask
   one question for the gaps plus how many variants (default 3, up to 8). At most two rounds.
2. **Concepts.** One named line each. Each variant uses a different font family, palette and layout
   approach; if a headline could be swapped between two without anyone noticing, redo one. Let the user
   adjust, add or drop, at most twice.
3. **Build.** Delivery follows the Claude Design protocol: ask the model once (Sonnet when nobody can
   answer), then render every variant's complete subagent prompt before dispatching: project id or
   binding, the approved brief or tokens, `.dc.html` steps, the verify loop, the design-taste patterns
   to avoid, and the deliverable
   `{ variant, file, status: "ok"|"blocked", open_url, blocked_reason?, notes? }` (`open_url` required
   when ok).
   - One concept: a plain Agent call.
   - Two or more: the workflow script is mandatory.

     ```js
     Workflow({ scriptPath: "<dev-kit-core>/references/workflows/design-variants.workflow.mjs", args: {
       variants: [{ name, prompt }, ...],   // 2..8
       operatorModel } })                   // the model answer, or "sonnet"
     ```

     `dev-kit-core-root` prints `<dev-kit-core>`. Resume a dead run with `resumeFromRunId`. The result
     lists `variants`, `blocked` and `dropped`; re-dispatch the last two or show them as missing.

     Model and effort: agent defaults, adjusted for this phase's risk per
     `<dev-kit-core>/references/model-routing.md`. The operator's model (`operatorModel`) wins.
4. **Compare.** Put the clean variants on one `.dc.html` board with labels, in the same project. Ask
   which they prefer and what to change, remix until one is approved, and confirm what you understood.
5. **Save** the winner and an `approved.json` (variant, feedback, date, screen name) as support files
   in the project, and carry the direction into Phase 6.
