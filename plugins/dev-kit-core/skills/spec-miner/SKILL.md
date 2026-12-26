---
name: spec-miner
description: "Reverse-engineering specialist that extracts specifications from existing codebases. Use when working with legacy or undocumented systems, inherited projects, or old codebases with no documentation. Invoke to map code dependencies, generate API documentation from source, identify undocumented business logic, figure out what code does, or create architecture documentation from implementation. Trigger phrases: reverse engineer, old codebase, no docs, no documentation, figure out how this works, inherited project, legacy analysis, code archaeology, undocumented features."
license: MIT
allowed-tools: Read, Grep, Glob, Bash
metadata:
  version: "1.1.0"
  domain: workflow
  triggers: reverse engineer, legacy code, code analysis, undocumented, understand codebase, existing system
  role: specialist
  scope: review
  output-format: document
  related-skills: specify, fullstack-guardian, architecture-designer
---

# Spec Miner

Recover a specification from existing code, looking both at architecture and data flow and at observable behaviour and edge cases (the tests show both).

Explore → Trace → Document: cover the entry points, configuration and core modules before writing anything, follow data and request paths, then record what the code does. Every observation cites a code location, inferences are marked apart from facts, and what you cannot tell goes under uncertainties. Include security and error-handling behaviour.

Write requirements in EARS form ("When [trigger], the system shall [action]"), with IDs `OBS-<AREA>-<NNN>`.

## Scaling: multi-module systems

Once a scoping pass has split the system into modules:

| Modules | Route |
|---|---|
| 2 or more | The Workflow below, mandatory |
| 1 | An inline `Agent` call |

Each module gets a read-only `spec-miner` subagent that writes no files and returns JSON. Combining the results (into a spec, or for `gate-reverse-engineer`'s callers a Legacy SDD, retrospective ADRs and a recovered-requirements seed file) stays in this turn, after all have returned.

Model and effort: agent defaults, adjusted for this phase's risk per ${CLAUDE_PLUGIN_ROOT}/references/model-routing.md.

```
Workflow({
  scriptPath: "<dev-kit-core>/references/workflows/legacy-explore.workflow.mjs",
  args: {
    modules: [{                     // required, 2 or more entries — the scoping pass's output
      name: "billing-service",      // required
      paths: ["src/billing/"],      // required, non-empty
      focusNotes: "...",            // optional
    }],
    specHints: ["..."],             // optional — shared context applied across every module
  }
})
```

`dev-kit-core-root` prints `<dev-kit-core>`. Resume a dead run with `Workflow({ scriptPath, resumeFromRunId: "<runId>" })`. A module in `unexploredModules` is a coverage gap; name it.

## Output Templates

Save to `docs/state/intel/mined-spec-<slug>.md`. It says what the code does, which nobody has asked for or approved, so it never goes in a milestone's `specs/`. Title `# Reverse-Engineered Specification: <name>`, then:

1. Technology stack and architecture
2. Module and directory structure
3. Observed requirements (EARS)
4. Non-functional observations (security, performance, error handling)
5. Inferred acceptance criteria (Given / When / Then)
6. Uncertainties and questions
7. Recommendations
