---
description: Establish project governance and write PROJECT.md for the milestone.
argument-hint: "[M]"
gate: always
---
Use the constitution skill. Then write PROJECT.md: what this project is, who it is for, what
success looks like for milestone <M>, any hard constraints known today, and a short "Product
principles" section: how the product should behave when a choice is open. On milestone 2+,
update the existing success definition instead and skip the spec-miner and doc-ingest blocks below.
Product behaviour belongs in PROJECT.md; engineering and governance rules in constitution.md.
If the project has no SECURITY.md threat model, write it from `security-model-template.md` in
`<dev-kit-core>/references/` (bare command `dev-kit-core-root` prints that root), asking the
operator only what the repo and earlier answers do not show.
