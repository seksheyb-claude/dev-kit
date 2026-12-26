---
description: Discovery wave 1 — sized to the phase's risk, from one mapper and one researcher up to the full six agents.
argument-hint: "[NN]"
gate: auto
precondition: case "$(awk -v p="<NN>" 'BEGIN{sub(/^0+/,"",p)} /^#/{f=0} /^#+ Phase /{n=$3; sub(/:.*/,"",n); sub(/^0+/,"",n); f=(n==p)} f && /^[*][*]Risk/{print tolower($2); exit}' docs/milestones/<M>/ROADMAP.md 2>/dev/null)" in small) false;; esac
asks: "Is this phase more than a small change — more than a few files, or anything sensitive or hard to undo?"
---
Use the context-restore skill. Use the level on the phase's `**Risk:**` line in the roadmap. If the line is missing, judge the level from `${CLAUDE_PLUGIN_ROOT}/RUNBOOK.md` § Phase risk, say which in one line, and carry on; a level you judged `small` ends this step with `skipped: risk small`. Run by hand on a phase marked `small`, use the `normal` set.

| Risk | Agents |
| --- | --- |
| `normal` | one `codebase-mapper` on the focus this phase needs most, and the `phase-researcher` |
| `high` | four `codebase-mapper`s, the `assumptions-analyzer`, and the `phase-researcher` |

**Model routing (mandatory, before dispatch).** Per references/model-routing.md § The routing step: build one descriptor per agent role — `codebase-mapper`, `phase-researcher`, and on `high` `assumptions-analyzer` — surface "workflow", profile research, signals declared per that doc's profile tables; write them keyed by role to a temp JSON; run `model-route.mjs --caller discover:map --batch <file>`; forward the output verbatim as `args.routing` on the Workflow call. "inherit" is a router decision — never skip the step to get it.

```js
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/discovery-map.workflow.mjs", args: { phase: "<NN>", risk, calibrationTier, roadmapPath, phaseDescription,   // required — calibrationTier from CLAUDE.md's Discovery Calibration section, "standard" if missing
  mapperFocus, milestone, scopePaths } })   // optional; mapperFocus: tech | arch | quality | concerns, `normal` only, default arch
```

Resolve `<dev-kit-core>` with the bare command `dev-kit-core-root`; resume a dead run with `Workflow({ scriptPath, resumeFromRunId: "<runId>" })`; re-run one dropped unit as a plain inline `Agent` call. Fold the assumptions and the relevant map findings yourself. Report the risk level and each open decision that needs research before planning: discovery wave 2 is decided on that verdict.
