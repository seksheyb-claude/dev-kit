---
description: Establish project governance, write PROJECT.md, and record this milestone's options.
argument-hint: "[M]"
gate: always
---
Use the constitution skill. Then write PROJECT.md: what this project is, who it is for, what success looks like for milestone <M>, hard constraints known today, and "Product principles", how the product behaves when a choice is open. On milestone 2+, update the success definition and add the principles if they are missing. Governance and engineering rules go in constitution.md, not here.

If the project has no SECURITY.md threat model, write it from `security-model-template.md` in `<dev-kit-core>/references/` (`dev-kit-core-root` prints that root); ask only what the repo and earlier answers do not show.

Then ask for the milestone options in one message, with a suggestion for each, and write them to OPTIONS.md in milestone <M>'s folder. One line each, `name: value`, nothing after the value:
- `market`, `premortem`, `product-loop`, `followups`: `on` or `off`
- `graph`: `on`, `off`, or `compare`, which alternates phases to measure whether the code graph helps

If the file exists, ask only for missing lines. Leave out a line nobody answered: its command asks later, and a missing `graph` counts as off.
