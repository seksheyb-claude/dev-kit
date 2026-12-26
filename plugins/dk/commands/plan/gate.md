---
description: The plan gate — when it runs, Wave 1 does not start until it returns gate_passed true. Small phases skip it.
argument-hint: "[NN]"
gate: auto
precondition: case "$(awk -v p="<NN>" 'BEGIN{sub(/^0+/,"",p)} /^#/{f=0} /^#+ Phase /{n=$3; sub(/:.*/,"",n); sub(/^0+/,"",n); f=(n==p)} f && /^[*][*]Risk/{print tolower($2); exit}' docs/milestones/<M>/ROADMAP.md 2>/dev/null)" in small) false;; esac
asks: "Is this phase more than a small change — more than a few files, or anything sensitive or hard to undo?"
blocking: true
---
Use the level on the phase's `**Risk:**` line in the roadmap. If the line is missing, judge the level from `${CLAUDE_PLUGIN_ROOT}/RUNBOOK.md` § Phase risk, say which in one line, and carry on; a level you judged `small` ends this step with `skipped: risk small`, which is a correct result. Run by hand on a phase marked `small`, run the gate.

Two members, gate-plan-review and the analyze pass, always run together through the Workflow script. Wave 1 does not start until it returns `gate_passed: true`; a gate that ran and returned nothing has not passed. Commit the review files, and any plan you fix before running it again.

Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.

```js
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/plan-gate.workflow.mjs", args: { phase: "<NN>", planPath, roadmapPath, sddPath, adrDir, specPath, graphifyPath,   // all required; planPath is an array of every PHASE/<NN>-*-PLAN.md; graphifyPath may be "none"
  obsidianPath, constitutionPath, routing } })                        // optional; routing only for agents that differ from their default
```

Resolve `<dev-kit-core>` with the bare command `dev-kit-core-root`; resume a dead run with `Workflow({ scriptPath, resumeFromRunId: "<runId>" })`.
