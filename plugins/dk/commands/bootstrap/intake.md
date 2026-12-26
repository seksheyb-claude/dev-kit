---
description: Adopt existing code or documents, once per repo — recover the SDD, ADRs and requirements, index the code, and take the security baseline.
argument-hint: "[M]"
gate: auto
precondition: "(git ls-files | grep -qvE '^(docs|wiki|[.]claude|[.]github)/|^[^/]*[.](md|txt)$|^[.][^/]*$|^LICENSE$' && ! test -f docs/global/architecture/SDD.md) || (! test -f docs/state/intel/SYNTHESIS.md && git ls-files '*.md' | grep -iE '(adr|prd|spec)' | grep -qvE '^(docs/(global|milestones|state)|[.]claude|wiki)/')"
asks: "Does this repo have undocumented existing code, ADRs/PRDs/specs outside the canonical locations, or both?"
---
Run the halves that apply, concurrently when both do. Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.

**Code.** Needs the dev-kit-backend plugin, which `init --here` enables. If legacy-modernizer is not available, enable the plugin and stop: it loads in a new session. Then the spec-miner skill, which writes a mined spec and never a milestone spec, the `dev-kit-core:gate-reverse-engineer` agent to promote what it mined, and legacy-modernizer on that recovered picture, recording its migration strategy as an ADR. Assess and plan only; step 8 builds.

**Documents.** With 2 or more, run the Workflow. With one, dispatch `dev-kit-core:doc-classifier` inline, then `dev-kit-core:doc-synthesizer`.
```
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/doc-ingest.workflow.mjs",   // `dev-kit-core-root` prints <dev-kit-core>
  args: { docs: [{ path }], routing } })   // docs: 2+; optional: outputDir, intelDir, mode, and routing for agents that differ from their default
```
**Then, one at a time, if the repo has code:** the graphify skill when `graph` is `on` or `compare` in the milestone's OPTIONS.md; if it fails, note it and carry on. Then the cso skill with no flags, the full audit, unless this repo already has one. Commit what this step wrote.
