---
description: Engineering-lens review of a high-risk plan — fix what it flags. Other lenses on request. Does not run the gate.
argument-hint: "[NN] [lenses]"
gate: auto
precondition: case "$(awk -v p="<NN>" 'BEGIN{sub(/^0+/,"",p)} /^#/{f=0} /^#+ Phase /{n=$3; sub(/:.*/,"",n); sub(/^0+/,"",n); f=(n==p)} f && /^[*][*]Risk/{print tolower($2); exit}' docs/milestones/<M>/ROADMAP.md 2>/dev/null)" in small|normal) false;; esac
asks: "Is this phase high risk — auth, payments, data migration, secrets, new architecture, or anything hard to undo?"
---
Use the level on the phase's `**Risk:**` line in the roadmap. If the line is missing, judge the level from `${CLAUDE_PLUGIN_ROOT}/RUNBOOK.md` § Phase risk, say which in one line, and carry on; a level you judged below `high` ends this step with `skipped: risk <level>` unless lenses were named.

Run `/dev-kit-core:plan-review eng` on phase <NN>'s whole plan set, or the lenses named in the arguments (`eng`, `design`, `devex`, `goal-backward`). Name the lens every time: with none, that command runs all four. Fix what it flags, commit the review files and the changed plans, then go to the plan gate, which is a separate step.
