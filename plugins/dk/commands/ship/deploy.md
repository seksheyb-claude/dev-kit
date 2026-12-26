---
description: Merge the PR after your yes, deploy, and check production health; offer a revert if it goes wrong.
gate: operator
asks: "Start the merge and deploy of this milestone's PR? A yes here starts the checks; the merge needs a second yes after the report."
---
Turn on the guard skill's destructive-command warnings and keep them on until this step ends. Set no
edit freeze.

Then use the land-and-deploy skill on this milestone's PR. Before merging it confirms that CI passed on
the current head and that nothing was pushed since the docs were checked, then shows me the readiness
report and waits for my yes. A yes to starting this step is not a yes to the merge. In an unattended run,
only the policy answer `approve-merge` can stand in for it, under the limits the skill sets.

If the docs check no longer covers the head, stop: that step runs again first. After the merge,
the work and the report go on `milestone/<M>-close`. Tell me the verdict, and what is live now.
