---
description: Phase discovery, sized to the phase's risk and to what planning still needs to know.
argument-hint: "[NN]"
gate: auto
precondition: case "$(awk -v p="<NN>" 'BEGIN{sub(/^0+/,"",p)} /^#/{f=0} /^#+ Phase /{n=$3; sub(/:.*/,"",n); sub(/^0+/,"",n); f=(n==p)} f && /^[*][*]Risk/{print tolower($2); exit}' docs/milestones/<M>/ROADMAP.md 2>/dev/null)" in small) false;; esac
asks: "Is this phase more than a small change — more than a few files, or anything sensitive or hard to undo?"
---
Take the level from the phase's `**Risk:**` line in the roadmap. If it is missing, judge it from `${CLAUDE_PLUGIN_ROOT}/RUNBOOK.md` § Phase risk, say so in one line and carry on; if you judge it `small`, end with `skipped: risk small`. Run by hand on a `small` phase, treat it as `normal`.

**Graph first.** If the repo has code and `dk-measure.mjs graph <M> <NN>` prints `on`, use the graphify skill, with `--update` if a graph exists. Any other result, or no such script, means off.

**Folder.** Find the phase's `<NN>-*` folder in milestone <M>. If there is none, create `<NN>-<slug>`, the slug being the phase name in the roadmap in lowercase with hyphens. Pass its path to every agent as `phaseDir`; other milestones reuse the same numbers.

**`normal`:** the `phase-researcher`, when the phase needs outside knowledge such as a new library or API. `codebase-mapper`s, when the repo is large (roughly 500 source files or more) and the codebase map does not cover this part; pick the focuses it needs. If neither applies, say so and go to the decisions.

**`high`:** wave 1 is four `codebase-mapper`s, the `assumptions-analyzer` and the `phase-researcher`. Write the results to CONTEXT.md, then run wave 2: the `pattern-mapper`, and one `advisor-researcher` per open decision. Above 5 decisions, keep the 4 with the highest blast radius and combine the rest into the fifth.

Two or more agents in a wave go through its Workflow; one is an inline `Agent` call, under its full name, `dev-kit-core:<name>`. Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.
```js
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/discovery-map.workflow.mjs", args: { phase: "<NN>", phaseDir, risk, calibrationTier, roadmapPath, phaseDescription, mapperFoci, research, milestone, scopePaths, routing } })   // `dev-kit-core-root` prints <dev-kit-core>; calibrationTier from CLAUDE.md, else "standard"; mapperFoci (tech | arch | quality | concerns) and research (boolean) size a normal phase
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/discovery-research.workflow.mjs", args: { phase: "<NN>", phaseDir, grayAreas: [{ name, description }], phaseContext, projectContext, calibrationTier, routing } })   // routing: only agents that differ from their default
```
Fold what came back into the phase's CONTEXT.md and RESEARCH.md yourself. Re-run a dropped agent inline, under its full name, and resume a dead run with `resumeFromRunId`.

**Decisions.** Write CONTEXT.md in the form of $(dev-kit-core-root)/references/context-template.md: assumptions nobody confirmed go under Claude's Discretion. Ask me every decision still open, in one message with your recommendation for each, and record each answer there and beside its entry in RESEARCH.md. If nobody can answer and the plan depends on one, end with the verdict `decision_needed`. Commit what this step wrote. Report the level, what ran and what is still open.
