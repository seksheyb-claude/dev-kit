---
description: The milestone gate — security always, plus the UI, devex, compliance and pentest lanes that apply. Records passed or BLOCKER.
argument-hint: "[URL]"
gate: always
blocking: true
---
If a phase's `VERIFICATION.md` has a human item without an answer, stop and name `/dk:verify:human`. A phase shipped UI when its roadmap entry has `**UI hint:** yes`; do not ask. Then ask me in one message, each with the answer you recommend, and stop for the answers: is there a developer-facing surface (API/CLI/SDK); is regulated data or industry in scope (GDPR/HIPAA/PCI/SOC2); is active exploitation authorized in writing? If nobody answers, the devex and compliance lanes run, and the pentest lane never does: an authorization you inferred is not one.

| Lane-wave units (the security half counts as one) | Dispatch |
| --- | --- |
| **2 or more** | **Workflow script — mandatory.** `$(dev-kit-core-root)/references/workflows/final-gate-lanes.workflow.mjs` |
| Exactly 1 | Plain inline `Agent` call — a Workflow for one agent is pure overhead |

Model and effort: agent defaults, adjusted for this phase's risk per $(dev-kit-core-root)/references/model-routing.md.

```js
Workflow({ scriptPath: "<dev-kit-core>/references/workflows/final-gate-lanes.workflow.mjs", args: {   // run the bare command dev-kit-core-root and substitute its output for <dev-kit-core>
  milestone, phases: [{ phaseId, phaseDir, threatModelPath: [every PHASE/<NN>-*-PLAN.md] }], lanes: { ui, devex, compliance, pentest }, securityGateScriptPath, securityGateArgs, appUrlHint, pentestAuthorization } })   // all required but the last two — 2+ phases, four strict booleans from the answers above, the resolved child path plus its verbatim args; optional routing is keyed by the agent that runs, so the security lane's key is `security-auditor`, not `security-gate`; pentestAuthorization says where the written authorization lives — without it, or without lanes.ui, the pentest lane is skipped and named in skippedLanes rather than failing the run
```

One wave: the security child (`/dev-kit-core:security-audit` carries its own route and barrier rules) beside design-reviewer in full mode with regression, the devex-review skill and the compliance-auditor agent; accessibility-tester and, if authorized, penetration-tester wait behind it for the URL design-reviewer releases and owns. The security lane and `cso` judge severity against the project threat model (the project-level `SECURITY.md`); say so in the verdict if the project has none, and pass its path as `threatModelPath` for any phase whose plans declared no threat model at all. Security counts as a unit, so security with every lane false is the exactly-one case — fan that audit inline instead. A **single-phase** milestone also routes the whole gate inline however many lanes it enabled: one security-auditor per /dev-kit-core:security-audit's table, then the enabled lanes, then the URL consumers behind design-reviewer, all under their `dev-kit-core:` names — the script requires 2+ phases. A dead run resumes via `Workflow({ scriptPath, resumeFromRunId: "<runId>" })`. A lane that did not start is in `deadLanes` with the error: run it inline. The design lane changes code only where a main user task cannot be completed on screen. It reports everything else, so the reviewed code stays as it was. If it did commit a fix, name the commits: `/dk:ship:pr` reviews them.

This gate runs in full whatever the phases' risk levels were. Merge what returns into one threat register yourself. Once every audit is back and **never** beside them, the cso skill in --diff mode over this milestone's changes; open threats block the ship. Then dependency-manager; a license question it cannot settle goes to the license-engineer skill if it is installed, otherwise to me. If the compliance lane returned an Interim Disclosure Assessment, save it at the path its agent file names and tell me first. End by writing and committing the gate record per `<dev-kit-core>/references/final-gate-record.md`, inline or not. Then say its verdict word, `passed` or `BLOCKER`, the lanes that passed, those that failed and any that did not run.
