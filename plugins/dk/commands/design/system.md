---
description: Establish the design system — runs once ever, not per phase. Pass a design system id to bind one.
argument-hint: "[product | uuid]"
gate: auto
precondition: "! test -f docs/global/design/DESIGN.md"
asks: "Does this project have UI, and no design system yet?"
---
If the spec has no UI, end with `skipped: no UI`.

Use the design-consultation skill for $ARGUMENTS: a product, or the id of a design system to bind.
Offer me "Variant shotgun" mode, which compares competing directions; this is the only step where
that choice is open. If it binds a system, use design-html for the reference implementation. If it
gives me a system-creation prompt, stop there; I will run this again with the id.
Either way, commit what this step wrote.
