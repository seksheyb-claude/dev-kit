# Core: discovery, planning and design

All entries are in `dev-kit-core`. Agents show their default model and effort.

## Product and requirements

### Skills

- **`constitution`**: Creates or amends `docs/global/project/constitution.md`, the binding rules that later steps check.
- **`specify`**: Runs one interview that ends in an approved `spec.md`. Can also test whether an idea is worth building.
- **`spec-review-cpo`**: The scope gate. Judges whether the spec solves the right problem at the right size.
- **`assumption-mapping`**: Lists the risky assumptions behind an idea, scores them, and designs cheap experiments.
- **`backlog-grooming`**: Cleans `BACKLOG.md`, refines the top stories and checks priorities.
- **`the-fool`**: Challenges a plan or decision, for example by pre-mortem or red team.

### Agents

- **`market-researcher`** (sonnet, medium): Researches market size, competitors or trends. Writes `MARKET.md` with sources.
- **`doc-classifier`** (haiku, low): Sorts one planning document into ADR, PRD, SPEC, DOC or UNKNOWN.
- **`doc-synthesizer`** (sonnet, medium): Merges classified documents into intel files and reports the conflicts.

## Architecture and planning

### Skills

- **`architecture-designer`**: Writes or updates the SDD, its ADRs and the architecture diagram.
- **`sdd-review-cto`**: The architecture gate. Judges the SDD and ADRs before the roadmap.
- **`writing-plans`**: Defines the plan format: goal, limits, task blocks and the check for each task.
- **`analyze`**: Read-only check that the plans agree with the spec and the constitution.
- **`plan-review-eng`**: Plan lens for failure handling, reuse, simplicity, tests and performance.
- **`plan-review-devex`**: Plan lens for the developer experience of an API, CLI, SDK or docs.
- **`plan-review-goal-backward`**: Plan lens that works back from the goal to find what no task delivers.
- **`spec-miner`**: Recovers a specification from existing code, with a code location for each claim.
- **`graphify`**: Builds, updates and queries the code graph in `docs/state/graphs/`.
- **`diagram`**: Draws a mermaid diagram from plain English and renders it to SVG or PNG.

### Agents

- **`project-researcher`** (sonnet, medium): Researches stack, features, architecture or pitfalls before the roadmap.
- **`research-synthesizer`** (sonnet, medium): Merges the four research files into `SUMMARY.md`.
- **`roadmapper`** (opus, medium): Splits a milestone into phases with a risk level each, in `ROADMAP.md`.
- **`phase-researcher`** (sonnet, medium): Researches outside knowledge that a phase needs, and writes `RESEARCH.md`.
- **`codebase-mapper`** (sonnet, medium): Maps one area of the codebase (tech, arch, quality or concerns) into documents.
- **`assumptions-analyzer`** (sonnet, medium): Returns the assumptions behind a phase, with evidence from the code.
- **`pattern-mapper`** (sonnet, low): Finds the existing code that each new file should copy, and writes `PATTERNS.md`.
- **`advisor-researcher`** (sonnet, medium): Researches one open decision and returns a comparison table.
- **`domain-researcher`** (sonnet, medium): Writes the domain and failure-mode sections of `AI-SPEC.md`.
- **`planner`** (opus, medium): Turns a phase into plans that builders can run in parallel.
- **`plan-reviewer`** (opus, medium): Reviews the plans through one lens: eng, design, devex or goal-backward.
- **`gate-plan-review`** (opus, medium): Runs the complexity scorer and one independent review, and returns the gate result.
- **`gate-reverse-engineer`** (opus, medium): Writes a legacy SDD, ADRs and recovered requirements for an undocumented repo.

## UX and design

### Skills

- **`design-consultation`**: Proposes one design system, previews it in Claude Design and writes `DESIGN.md`.
- **`design-html`**: Turns an approved design into a Claude Design screen.
- **`design-handoff`**: Writes the color, type and component sheet that the codebase builder needs.
- **`plan-review-design`**: Plan lens that finds the missing design decisions and adds them to the plan.

### Agents

- **`ui-researcher`** (sonnet, medium): Writes `UI-SPEC.md`, the design contract for a UI phase.
- **`ui-checker`** (sonnet, medium): Checks `UI-SPEC.md` and returns BLOCK, FLAG or PASS.
- **`design-reviewer`** (sonnet, medium): Reviews the running UI. Report-only in the phase review; also fixes at the final gate.
- **`accessibility-tester`** (sonnet, medium): Tests WCAG compliance and reports violations with fixes.
