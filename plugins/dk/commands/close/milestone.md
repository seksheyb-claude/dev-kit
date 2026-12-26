---
description: Close the milestone by hand — freeze docs, move the pointer, tag, then read the backlog.
argument-hint: "[M]"
gate: always
---
Only once nothing is on fire, close the milestone out by hand — no dev-kit asset does this.

First run `dk-vault.mjs check`. Save any artifact it lists as waiting with the vault-save skill, fix
the problems it reports, and commit `wiki/`. Exit 3 means no notes were checked; report that.

Then freeze milestone <M>'s docs as a historical record (leave `wiki/` in place), move the position
pointer off its last phase and onto the next milestone, and tag the merged commit `<M>`. Then read the
backlog: if it has Now or Next items, tell me what the next milestone would be scoped from; if only
Later or Icebox, we are done.
