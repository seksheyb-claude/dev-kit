---
name: architecture-designer
description: Use when designing or changing a system's architecture, choosing between technologies or patterns, or writing Architecture Decision Records (ADRs). Writes the system design document (SDD), its ADRs and the architecture diagram. Not for reviewing a finished SDD, code-level patterns, or database-only work.
license: MIT
---

# Architecture designer

Design the simplest system that meets the spec, and record why each important choice was made. If the project
already has an SDD, update it; do not start again.

| Output | Path |
|---|---|
| System design | `docs/global/architecture/SDD.md` |
| Public overview | `docs/global/architecture/ARCHITECTURE.md` |
| Decisions | `docs/global/architecture/adr/NNNN-<slug>.md` |

## 1. Inputs

Read the milestone's spec, `docs/global/project/constitution.md`, the current SDD and ADRs, and the existing
code. Settle the numbers that drive the design: load, data size, response time, availability, how much data may be
lost, compliance, budget, and who will run it. Ask for the ones that could change the design, and record the rest
as assumptions.

**Recall earlier decisions.** Query the vault once, per `${CLAUDE_PLUGIN_ROOT}/references/vault-recall.md`, for
types 1 and 3 on this subject. An ADR names the option that lost; the vault also holds the evidence that ruled it
out. If you now decide against an earlier note or ADR, say so and mark the old one as superseded.

## 2. Design

- Start from the smallest design that works, and add a part only when a requirement needs it.
- Compare real alternatives for each important choice, with their costs, including the cost of running them.
- For each part, say what happens when it fails.
- Check facts that change, such as versions, limits and prices, in current sources.

`sdd-review-cto` reviews the result against these points.

## 3. ADRs

Write one for each decision that is hard to undo or that someone will question later. Fix the list and assign the
`NNNN` numbers first, so that no two files collide.

| ADRs | Do |
|---|---|
| **2 or more** | **Run the workflow.** `Workflow({ scriptPath: "<dev-kit-core>/references/workflows/adr-draft.workflow.mjs", args: { adrs: [{ nnnn, title, prompt }] } })`, with the output of the bare command `dev-kit-core-root` for `<dev-kit-core>`. A dead run resumes with `resumeFromRunId` |
| Exactly 1 | Write it yourself |

Model and effort: agent defaults, adjusted for this phase's risk per
`${CLAUDE_PLUGIN_ROOT}/references/model-routing.md`.

Each `prompt` is complete, because the script passes it on unchanged. It holds:

- a summary of the requirements, and the one decision that this ADR records, with its alternatives and evidence
- the text of `references/adr-template.md`
- the exact output path, and the instruction to write only that file
- the return value: `{ nnnn, path, outcome: "written" | "blocked", note }`. `outcome` says whether the file was
  written; it is not the ADR's Status

## 4. Write the SDD

When the ADRs are done, write `SDD.md` and `ARCHITECTURE.md` yourself. The drafting agents never touch them.

The SDD has these sections: Requirements (functional, non-functional with numbers, constraints), High-Level
Architecture, Component Details, Data, Key Decisions (each links to its ADR), Scaling, Security Considerations,
Failure Modes (failure, effect, response), Risks. Leave an existing `## CTO Review` section as it is.

For the diagram, invoke the `diagram` skill via the Skill tool. A reader must be able to tell from the diagram
alone what talks to what, and across which boundary. It shows:

- every main component, named for what it does
- the boundaries between client and server, between services, and to third parties
- data stores and queues, distinct from services
- the main request, from start to finish

Finish with the decisions you made, the assumptions, and the questions only the operator can answer.
