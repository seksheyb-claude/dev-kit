---
description: Review the phase once, fix what was found in one pass, and re-check the fixes. At most 3 rounds.
argument-hint: "[NN] [branch]"
gate: always
---
First settle the test framework: when the repo has none, `/dev-kit-core:qa` in full mode sets one up.
That writes to the tree, so tell me before you do it, and finish it before round 1.

Then review phase <NN> on <branch> under part 1 of the code-review-protocol skill. Take the risk level
from the phase's roadmap entry, freeze the head, and run the round through the review-finders workflow.
Triage the reports into one set, fix it in one bugfix-wave with <branch> as source, and follow the
returned `nextStep`. If P0 or P1 is still open after round 3, or a review is still unfinished, stop and
ask me. At the end, list the P3, P4 and pre-existing problems you left, and use the learn skill for
lessons that outlast this phase.
