---
description: Establish the design system — until one is bound, or you decide to work without Claude Design. Pass a design system id to bind one.
argument-hint: "[product | uuid]"
gate: auto
precondition: "! grep -qsE '(claude_design_system_id: *[0-9A-Za-z]|claude_design: *none)' docs/global/design/DESIGN.md"
asks: "Does this project have UI, and no design system bound yet?"
---
If the spec has no UI, end with `skipped: no UI` and ask nothing.

Use the design-consultation skill for $ARGUMENTS: a product, or the id of a design system to bind.
Offer me "Variant shotgun" mode, which compares competing directions; this is the only step where
that choice is open. If it binds a system, use design-html for the reference implementation. If it
gives me a system-creation prompt, stop there; I will run this again with the id. If I choose to work
without Claude Design, DESIGN.md records that, and this step does not run again.
Either way, commit what this step wrote.
