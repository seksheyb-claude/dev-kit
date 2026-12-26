---
description: Start the milestone branch, establish project governance, write PROJECT.md, and record this milestone's options.
argument-hint: "[M]"
gate: always
---
First check out `milestone/<M>`. If it does not exist, create it with `git checkout -b`: for the project's first milestone from the current HEAD, otherwise from the default branch after `git pull --ff-only` (without a remote, skip the pull). If the last milestone's `-close` PR is still open, or the pull fails, stop and tell me.

Use the constitution skill. Then write PROJECT.md: what this project is, who it is for, what success looks like for milestone <M>, hard constraints known today, and "Product principles", how the product behaves when a choice is open. On milestone 2+, update the success definition and add the principles if they are missing. Governance and engineering rules go in constitution.md, not here.

If the project has no SECURITY.md threat model, write it from `security-model-template.md` in `<dev-kit-core>/references/` (`dev-kit-core-root` prints that root); ask only what the repo and earlier answers do not show.

Then ask for the milestone options in one message, with a suggestion for each, and write them to OPTIONS.md in milestone <M>'s folder. One line each, `name: value`, nothing after the value:
- `market`, `premortem`, `product-loop`, `followups`: `on` or `off`
- `graph`: `on`, `off`, or `compare`, which alternates the phases that are not `small` to measure whether the code graph helps

In the same message, unless the repo or an earlier answer shows it, ask with a suggestion: should CI run the tests on every PR (a constitution rule, so that a phase builds it), and which remote does the project use? If there is none, or the default branch is not pushed, offer to set that up now, and push only after my yes; staying local means no PR at the end. Record the remote in PROJECT.md.

If the options file exists, ask only for missing lines. Leave out a line nobody answered: its command asks later, and a missing `graph` counts as off.

Commit what this step wrote, and the scaffold if init left it uncommitted.
