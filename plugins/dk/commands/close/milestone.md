---
description: Close the milestone — short retrospective, vault check, freeze docs, move the pointer, tag, then read the backlog.
argument-hint: "[M]"
gate: always
---
Only once nothing is on fire. No dev-kit asset does this, so work through it in order:

1. Write milestone <M>'s `RETROSPECTIVE.md` in one page: what shipped, what went wrong and why, what to change. Take it from the phase summaries, review findings, verification gaps, postmortems and merged PRs. Run `dk-measure.mjs report <M>` and include its numbers; `null` means not measured. If the script is missing or fails, say so there and go on. Put each agreed change in the backlog.
2. Run `dk-vault.mjs check`. Save any artifact it lists as waiting, the retrospective included, with the vault-save skill, fix the problems it reports, and commit `wiki/`. Exit 3 means no notes were checked; report that.
3. Freeze the milestone's docs as a historical record (leave `wiki/` in place), move the position pointer onto the next milestone, and tag the merged commit `<M>`.
4. Read the backlog. If it has Now or Next items, tell me what the next milestone would be scoped from; if only Later or Icebox, we are done.
