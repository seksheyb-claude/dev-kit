# MVP mode

Each task adds something a user can do. The whole phase works this way or none of it does.

The roadmap goal must be a user story: `As a [role], I want to [capability], so that [outcome].` If it
is not, return that to the orchestrator; do not invent one. Put it in the lowest-numbered plan, after
the Parallel Execution Map:

```markdown
## Phase Goal

**As a** [role], **I want to** [capability], **so that** [outcome].
```

Order the work like this:

1. A failing end-to-end test of the main path.
2. The thinnest path from UI to data that passes it. Side branches may be stubs; the main path is real.
3. Real behaviour in place of every stub, then validation, error states and empty states, as far as the
   acceptance criteria ask.

Every stub is replaced within this phase.

## Walking skeleton

`WALKING_SKELETON=true` applies to phase 1 of a new project. Build the smallest capability that proves
the whole stack: scaffold, one real route, one real database read and write, one UI action wired to the
API, and a dev deployment or one command that runs it all locally.

Also write `PHASE/<NN>-<MM>-SKELETON.md`. Later phases build on its choices without reopening them:

```markdown
# Walking Skeleton — [Project]

**Phase:** <NN>

## Capability Proven End-to-End
[One sentence]

## Architectural Decisions

| Decision | Choice | Rationale |
|---|---|---|
| Framework | | |
| Data layer | | |
| Auth | | |
| Deployment target | | |
| Directory layout | | |

## Out of Scope
[What later phases add]
```
