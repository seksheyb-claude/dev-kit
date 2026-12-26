---
description: Run a security audit — scan for vulnerabilities and verify declared threat mitigations exist in code — dispatch the security-auditor agent.
---

Parse `$ARGUMENTS` for an optional scope (paths, subsystem, or focus area; default: the whole repo or current change).

Dispatch `agents/security-auditor` over that scope.

Expected output: severity-ranked security findings with locations and remediation guidance.

## Milestone-wide fan-out

When the scope is a whole milestone rather than one change, audit **one phase at a time, in parallel** — one
`security-auditor` per phase, each scoped to the threat model *that phase declared*, never to the current diff.
Route on how many phases the milestone shipped:

| Phases in the milestone | Route |
|---|---|
| **2 or more** | **Workflow script — mandatory.** `${CLAUDE_PLUGIN_ROOT}/references/workflows/security-gate.workflow.mjs` |
| Exactly 1 | Plain inline `Agent` call — a Workflow for one agent is pure overhead |

Model and effort: agent defaults, adjusted for this phase's risk per ${CLAUDE_PLUGIN_ROOT}/references/model-routing.md.

```
Workflow({
  // run the bare command dev-kit-core-root and substitute its output for <dev-kit-core>
  scriptPath: "<dev-kit-core>/references/workflows/security-gate.workflow.mjs",
  args: {
    milestone: "<M>",              // required
    phases: [                      // required, 2 or more
      { phaseId, phaseDir, threatModelPath: [...] }, // one entry per phase the milestone shipped; threatModelPath is every PHASE/<NN>-*-PLAN.md
    ],
  },
})
```

A dead run resumes via `Workflow({ scriptPath, resumeFromRunId: "<runId>" })`.

The script has zero judgment: it dispatches one auditor per phase, waits, and concatenates what they return —
it never dedupes. Merging the per-phase results into one threat register is yours, and so is the ordering that
follows: `cso` in `--diff` mode runs only once **every** auditor is back and never beside them (it needs the
whole register to diff against), and `dependency-manager` runs only after `cso`, because it rewrites the
manifests and lockfiles `cso` just fingerprinted. Do not add `security-reviewer` as a second parallel scanner
over the same ground — that ban is about a redundant scanner, not about this per-phase fan-out.

An unaudited phase is never a clean phase: the script returns `unauditedPhases` separately from `openThreats`
and `couldNotVerify`, precisely so a dropped auditor cannot read as a pass.
