---
description: Index the repo graph and the vault, and take the milestone's security baseline.
gate: auto
precondition: "test -n \"$(git ls-files)\""
asks: "Is there anything to index — the doc corpus above, existing code, or a vault?"
---
Use the graphify skill, with `--update` if a graph already exists; if it fails, note it and carry
on. Then, only if this project has a vault with notes in it, run `dk-wiki-retrieve-setup.sh` from
this plugin's `bin/` — it is idempotent, and `--check` reports without provisioning; if it fails,
note it and carry on, since the vault stays readable at page granularity either way. Then, only if
the repo has code, the cso skill with no flags — the full audit, not `--diff` — for this
milestone's security baseline. One per turn; none can be fanned out.

**Session boundary.**
