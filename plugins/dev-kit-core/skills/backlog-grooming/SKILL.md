---
name: backlog-grooming
description: Use when grooming, refining, or cleaning up a product backlog — estimating stories, writing acceptance criteria, pruning zombie items, and preparing sprint-ready work. Triggers on "groom backlog", "backlog refinement", "backlog grooming", "clean up backlog", "refine stories", "sprint refinement", "backlog management".
license: MIT
metadata:
  version: "1.0.0"
  domain: product-management
  triggers: backlog grooming, backlog refinement, story points, estimation, definition of ready, acceptance criteria
  role: product-owner
  scope: process
  output-format: document
  related-skills: assumption-mapping, specify
---

# Backlog Grooming

The record is `docs/global/requirements/BACKLOG.md`: one file, one taxonomy, shared with other skills that append candidate or descoped items. This skill owns it.

## Backlog Categories

- **Now**: sprint-ready, estimated, detailed
- **Next**: roughly defined, next 2 to 3 sprints
- **Later**: directional intent
- **Icebox**: parked, revisit quarterly
- **Won't Do**: rejected, with the reason

## Grooming Session

### Part 1: Backlog Hygiene

Archive or delete stories with no action for over 90 days, merge duplicates, flag stories that have sat ready for 3 or more sprints, and check priorities against current strategy.

### Part 2: Story Refinement

For each of the top 5 to 8 candidate stories: check it is understandable, make the acceptance criteria specific and testable, list open questions, find dependencies, and estimate (Fibonacci story points, 13 or more means split it; or t-shirt sizes for rough roadmap work).

### Part 3: Priority Review

Do the top items reflect current priorities, did anything change that reorders them, and should anything move from Next to Now?

## Story Readiness Checklist (Definition of Ready)

- Acceptance criteria are clear and testable, and test scenarios are drafted
- Design is available, if it has UI
- Dependencies are identified and resolved
- Estimated, and fits in one sprint
- Under the Theme→Pillar→US-xxx hierarchy, it carries its global `US-xxx` ID and Pillar (see the specify skill)

## Parallel refinement

Stories in a batch do not depend on each other, so refine them in parallel. Refiners never write
`BACKLOG.md`: it is one shared file, so this session does the single merge write. Parts 1 and 3 are
whole-file passes and stay in this session.

| Stories in the batch | Route |
|---|---|
| 2 to 8 | The Workflow below, mandatory |
| 1 | An inline `Agent` call |

Model and effort: agent defaults, adjusted for this phase's risk per ${CLAUDE_PLUGIN_ROOT}/references/model-routing.md.

```
Workflow({
  scriptPath: "<dev-kit-core>/references/workflows/backlog-groom.workflow.mjs",
  args: {
    stories: [{                           // required, 2-8 entries
      id: "US-042",                       // required — the merge join key back into BACKLOG.md
      title: "...",                       // required
      currentText: "...",                 // current backlog entry verbatim, or omit for a new candidate
      category: "Next",                   // current Now/Next/Later/Icebox/Won't Do bucket
    }],
    backlogPath: "docs/global/requirements/BACKLOG.md", // required — read-only context, never a write target
    estimationMethod: "story-points",     // optional — "story-points" | "t-shirt"
    contextPaths: ["docs/milestones/<M>/ROADMAP.md"], // optional
  }
})
```

`dev-kit-core-root` prints `<dev-kit-core>`. The call runs in the background and returns
`{ refined, droppedStories }`. Merge `refined` into `BACKLOG.md`, re-sorted by the categories below.
A story in `droppedStories` is still unrefined: leave its entry alone and do not mark it ready.
Resume a dead run with `Workflow({ scriptPath, resumeFromRunId: "<runId>" })`.

## Report

Stories ready and stories needing work, anything archived or deleted with the reason, and what to refine next.
