# Checkpoints

A checkpoint is a task that stops the build for a person. Set `autonomous: false` on its plan. Do
everything a CLI or API can do first; a person is for judgment and for steps that have no automation.
One checkpoint at the end of a piece of work is better than one per task.

With `workflow.human_verify_mode=end-of-phase`, do not plan `checkpoint:human-verify` tasks. Put a
`<human-check>` in the task's `<verify>` instead, and verification collects them.

| Type | Use for |
|---|---|
| `checkpoint:human-verify` | Look, feel and flows that need a person's eye |
| `checkpoint:decision` | A choice that changes the direction of the work |
| `checkpoint:human-action` | A step with no API: an emailed link, an SMS code, an account approval |

An authentication error during the build becomes a checkpoint at that moment. Do not plan for it.

```xml
<task type="checkpoint:human-verify" gate="blocking">
  <what-built>[What is ready to look at]</what-built>
  <how-to-verify>[URL or command, what to do, what they should see]</how-to-verify>
  <resume-signal>Type "approved" or describe the problem</resume-signal>
</task>

<task type="checkpoint:decision" gate="blocking">
  <decision>[The question]</decision>
  <context>[Why it matters now]</context>
  <options>
    <option id="option-a"><name>[Name]</name><pros>[Gains]</pros><cons>[Costs]</cons></option>
  </options>
  <resume-signal>Select an option</resume-signal>
</task>
```

## Installing packages (npm, pip, cargo)

A package is approved when an accepted ADR, the SDD that passed its gate or a locked decision names it, or the
lockfile already has it. Plan its install without a checkpoint and do not ask about it again. The task's `<verify>` still proves that it is the
genuine package: the exact name, with a registry entry that points to the project's official repository. If it does
not, the builder installs nothing and returns `NEEDS_CONTEXT`.

Any other new package takes its level from the `## Package Legitimacy Audit` table in `PHASE/RESEARCH.md`, or is
`[ASSUMED]` when there is none. An audit result of `[SUS]` or `[SLOP]` also overrides an approval.

- `[ASSUMED]` or `[SUS]`: put a `checkpoint:human-verify` task with `gate="blocking-human"` before the
  install, linking the package's registry page. `workflow.auto_advance` never approves it.
- `[SLOP]`: do not install it.
- Add this row to the threat register:
  `| T-<NN>-SC | Tampering | package installs | mitigate | genuine-package check on each install; a person approves [ASSUMED] and [SUS] packages |`
