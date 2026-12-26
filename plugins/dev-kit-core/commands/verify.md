---
description: Verify that a phase or change achieves its goal, with evidence — dispatch the verifier agent.
---

Dispatch the `verifier` agent on `$ARGUMENTS`: a phase, a plan, or a goal in words. The default is the current change's stated goal.

Report its verdict with the evidence behind it:

- `passed`: the goal is met and nothing is left to check.
- `gaps_found`: something is missing, broken or untested. For a phase, a gap plan is ready to build; build it and verify again.
- `human_needed`: no gaps, but something could not be settled without a person, such as an app that could not be run. This is not a pass.
