---
description: Close the milestone — short retrospective, vault check, freeze docs, move the pointer, one small PR, tag, then read the backlog.
argument-hint: "[M]"
gate: always
---
Only once nothing is on fire. Work on `milestone/<M>-close`, which the deploy step created; if it is missing, create it from the updated default branch. No dev-kit asset does this, so work through it in order:

1. Write milestone <M>'s `RETROSPECTIVE.md` in one page: what shipped, what went wrong and why, what to change. Take it from the phase summaries, review findings, verification gaps, postmortems and merged PRs. Run `dk-measure.mjs report <M>` and include its numbers; `null` means not measured. If the script is missing or fails, say so there and go on. Put each agreed change in the backlog.
2. Run `dk-vault.mjs check`. Save any artifact it lists as waiting, the retrospective included, with the vault-save skill, fix the problems it reports, and commit `wiki/`. Exit 3 means no notes were checked; report that.
3. Freeze the milestone's docs as a historical record (leave `wiki/` in place), and commit. Under `/dk:run` it moves its pointer to the next milestone in that commit; by hand, leave its files alone. Write nothing to the repo after this.
4. Push the branch and open one small PR. It holds records and backlog, no source code. Show me what it changes and ask for one yes to merge it, push the tag and delete the two branches. In a cloud session (`CLAUDE_CODE_REMOTE` is `true`) ask for the merge only, and say that I must push the tag and delete the branches myself. Unattended, leave the PR open and stop.
5. After my yes, merge it and update the local default branch. Tag the merge commit of the milestone's own PR, not of this one, as `<M>` and push the tag. Then delete `milestone/<M>` and `milestone/<M>-close`, here and on the remote. In a cloud session keep the branches, and give me the commands for the tag and the remote branches, with the full commit id.
6. Read the backlog. If it has Now or Next items, tell me what the next milestone would be scoped from; if only Later or Icebox, we are done.
