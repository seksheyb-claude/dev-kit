---
description: Build the phase in waves of parallel tracks, UI included, on the milestone branch; end at finishing-a-development-branch with "keep".
argument-hint: "[NN]"
gate: always
---
Use the sprint-execution skill for phase <NN>, over all of its plans, with `milestone/<M>` as integration
branch, checked out in the main working tree. Only the tracks get worktrees. Builders test their own work
and you test after each merge; review is step 10, verification step 11.

Name in each track's brief the skill that owns its surface, from the lanes enabled at step 2, and show
me that mapping before you dispatch. Add where they apply: the threat-model rows a track has to mitigate
(auth, input, crypto; security-auditor checks them later), fullstack-guardian (both ends together),
refactoring-specialist (existing code), guard in safety mode (prod, shared or destructive).

If the phase ships UI, use design-html for its screens (unless DESIGN.md says `claude_design: none`) and then
design-handoff, beside wave 1's non-UI tracks. UI tracks wait for the handoff and get it in their briefs.

Between waves, save lessons that outlast the phase with the vault-save skill. At finishing-a-development-branch's menu take **keep**: the branch still has to pass steps 10 to 12.
