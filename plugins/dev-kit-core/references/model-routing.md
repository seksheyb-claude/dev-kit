# Model and effort

Each agent's file sets its default `model` and `effort`. Start the agent without either and those apply.
Pass a value only when this page changes the default.

## Adjust for phase risk

Risk is the `**Risk:**` line of the phase in `ROADMAP.md`.

| Risk | Effort | Model |
|---|---|---|
| `small` | one step lower | default |
| `normal`, or work outside a phase | default | default |
| `high` | one step higher | default |

The steps are `low`, `medium`, `high`. Nothing goes below `low` or above `high`.

Risk never lowers `security-auditor`, `penetration-tester`, `verifier`, `code-review-gate`, or the
`finding-verifier` role in `cso`.

A model or effort the operator names for the work wins over everything here, including the ceiling.
Only the operator's own words count; never choose `xhigh` or `max` yourself.

## Pass an adjustment

- **`Agent` call:** add only the changed value, such as `effort: "high"`.
- **Workflow script:** `args.routing: { "plan-reviewer": { effort: "high" } }`, with one key per role that
  differs. The script's header lists its keys. Leave `routing` out when nothing differs.

A value passed on a call wins over the agent's file, which wins over the session's setting. The
exception is the `CLAUDE_CODE_EFFORT_LEVEL` environment variable, which overrides every effort. Passing
effort on an `Agent` call needs Claude Code 2.1.292 or later.

## Agents without a file

Workflow scripts set a default for their unnamed roles, and `args.routing` overrides it by role name. For
an inline `Agent` call to a general agent, pass both values from this table. Use it for a new agent file
too.

| Work | Model | Effort |
|---|---|---|
| Lookup, extraction, formatting, status, sync | `haiku` | `low` |
| Summary or small edit with clear instructions | `sonnet` | `low` |
| Draft from an agreed brief; everyday code; clear bug fix; fact-finding with sources; visual QA | `sonnet` | `medium` |
| Planning, solution design, argument; bug with no known cause; a run that makes decisions | `opus` | `medium` |

Client-facing or important work alone is never a reason for `opus` or `high`.

## Build tracks

Tracks in a plan and in `bugfix-wave` vary in size, so they are scored instead: signals from
`references/complexity-signals.md`, checked by `complexity-score.mjs`. Dispatch each track with its
declared values and do not apply the risk table to them.
