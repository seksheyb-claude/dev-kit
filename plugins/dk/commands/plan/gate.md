---
description: The plan gate — when it runs, Wave 1 does not start until it returns gate_passed true. Small phases skip it.
argument-hint: "[NN]"
gate: auto
precondition: case "$(awk -v p="<NN>" 'BEGIN{sub(/^0+/,"",p)} /^#/{f=0} /^#+ Phase /{n=$3; sub(/:.*/,"",n); sub(/^0+/,"",n); f=(n==p)} f && /^[*][*]Risk/{print tolower($2); exit}' docs/milestones/<M>/ROADMAP.md 2>/dev/null)" in small) false;; esac
asks: "Is this phase more than a small change — more than a few files, or anything sensitive or hard to undo?"
blocking: true
---
Use the level on the phase's `**Risk:**` line in the roadmap. If the line is missing, judge the level from `${CLAUDE_PLUGIN_ROOT}/RUNBOOK.md` § Phase risk, say which in one line, and carry on; a level you judged `small` ends this step with `skipped: risk small`, which is a correct result. Run by hand on a phase marked `small`, run the gate.

Two members, gate-plan-review and the analyze pass, always run together through the Workflow script. Wave 1 does not start until it returns `gate_passed: true`; a gate that ran and returned nothing has not passed.

**Model routing (mandatory, before dispatch).** Per references/model-routing.md § The routing step: build one descriptor per agent role — `gate-plan-review`, `analyze` — surface "workflow", profile review, signals declared per that doc's profile tables; write them keyed by role to a temp JSON; run `model-route.mjs --caller plan:gate --batch <file>`; forward the output verbatim as `args.routing` on the Workflow call. "inherit" is a router decision — never skip the step to get it.

```js
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/plan-gate.workflow.mjs", args: { phase: "<NN>", planPath, sddPath, adrDir, specPath, graphifyPath,   // all required; graphifyPath may be "none"
  obsidianPath, constitutionPath } })                                 // optional
```

Resolve `<dev-kit-core>` with the bare command `dev-kit-core-root`; resume a dead run with `Workflow({ scriptPath, resumeFromRunId: "<runId>" })`.
