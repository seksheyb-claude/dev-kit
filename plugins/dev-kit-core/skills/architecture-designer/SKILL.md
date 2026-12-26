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
lost, compliance, budget, and who will run it. Settle the setting too: where it runs and on which operating system,
the runtime version and when its support ends, who restarts it, and where copies of the data go. Before you
design, ask in one message, with a recommendation each, for all of these that could change the design, its risks or
its launch steps. Record the rest as assumptions.

**Recall earlier decisions.** Query the vault once, per `${CLAUDE_PLUGIN_ROOT}/references/vault-recall.md`, for
types 1 and 3 on this subject. An ADR names the option that lost; the vault also holds the evidence that ruled it
out. If you now decide against an earlier note or ADR, say so and mark the old one as superseded.

## 2. Design

- Start from the smallest design that works, and add a part only when a requirement needs it.
- Compare real alternatives for each important choice, with their costs, including the cost of running them.
- For each part, say what happens when it fails.
- Name every package the build will add, test tools included, such as one for browser tests when there is UI. A
  design that passes its gate approves them.
- Check facts that change, such as versions, limits and prices, in current sources.

`sdd-review-cto` reviews the result against these points.

## 3. ADRs

Write one only for a choice that is costly to reverse or was contested: a real alternative nearly won, or the
operator or a reviewer disagreed. A small app has a few. Every other choice is one line with its reason under Key
Decisions in the SDD. Fix the list and assign the `NNNN` numbers first, so that no two files collide.

| ADRs | Do |
|---|---|
| **5 or more** | **Run the workflow.** `Workflow({ scriptPath: "<dev-kit-core>/references/workflows/adr-draft.workflow.mjs", args: { adrs: [{ nnnn, title, prompt }] } })`, with the output of the bare command `dev-kit-core-root` for `<dev-kit-core>`. A dead run resumes with `resumeFromRunId` |
| Up to 4 | Write them yourself |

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
Architecture, Component Details, Data, Key Decisions (with the ADR, where there is one), Scaling, Security Considerations,
Failure Modes (failure, effect, response), Risks. Leave an existing `## CTO Review` section as it is.
Length follows the system: for one process and one database, two or three pages. A section with nothing to decide is
one line. Point to the spec and the ADRs; do not repeat them.

For the diagram, invoke the `diagram` skill via the Skill tool. A reader must be able to tell from the diagram
alone what talks to what, and across which boundary. It shows:

- every main component, named for what it does
- the boundaries between client and server, between services, and to third parties
- data stores and queues, distinct from services
- the main request, from start to finish

Finish with the decisions you made and the assumptions. A question that turned up on the way is asked before the
SDD is written, not left for the gate.
