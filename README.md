# dev-kit

A Claude Code marketplace of **`dev-kit-core`, 7 stack-lane plugins, and `dk`, the
orchestration layer**: 140 skills, 39 agents, and 40 pipeline commands that walk a project
from idea to shipped milestone through a 16-stage pipeline with blocking gates, parallel
agent waves, and a set model and effort for each agent. It merges six upstream libraries
(superpowers, spec-kit, gstack, get-shit-done, claude-skills,
awesome-claude-code-subagents) into one de-duplicated architecture; see
[ATTRIBUTION.md](ATTRIBUTION.md). Install is one line:
`/plugin marketplace add seksheyb-claude/dev-kit`.

## Why this beats vanilla Claude Code

Vanilla Claude Code gives you one session, one model for everything in it, ad-hoc
prompting, and no memory of process across a `/clear`. Nothing checks the plan before you
build against it, and every subagent you dispatch inherits whatever model you happen to be
sitting on. dev-kit adds seven things on top, each of which you can verify in this repo:

- **A staged pipeline with blocking gates, grounded in real research.**
  `/dk:requirements:scope-gate`, `/dk:arch:gate`, `/dk:plan:gate` and `/dk:final:gate` are
  marked `blocking: true`: a `REVISE`, `UNSOUND`, `gate_passed: false` or `human_needed`
  verdict halts the run in every mode. What reaches those gates isn't a guess — a roster of
  specialized researchers (`phase-researcher`, `project-researcher`, `market-researcher`,
  `domain-researcher`, `advisor-researcher`) reads docs, the web, and the codebase when the work needs
  it, `/dk:requirements:specify` ends in a spec you approved, and `/dk:verify:phase` verifies the
  phase goal independently of whoever built it.
- **A model and effort for each job.** Every agent file sets its own default: haiku at low effort for
  finding things, sonnet for clear steps, opus for planning and judging. The phase's risk raises or lowers
  the effort one step, never above `high`, and never lowers a security agent, `verifier` or
  `code-review-gate`. A model or effort you name wins. Build tracks are scored by
  [code](plugins/dk/scripts/complexity-score.mjs) from the signals in the plan, so the same signals always
  give the same tier.
- **Measured, not assumed.** Each verified phase records its time, tokens, agents, findings and gaps. With
  `graph: compare`, phases alternate with and without the code graph, so you can see whether it pays.
- **Parallel execution instead of one serial context.** `/dk:build:waves` runs a phase's
  tracks as waves of subagents in their own git worktrees; `/dk:discover:phase` fans out up to
  six agents in a single wave. Independent work happens side by side, not sequentially in one
  context window.
- **Lane-scoped context.** Install `dev-kit-core` everywhere and add lanes per project, so
  a Spring + React project loads 85 skills, not all 140. The skill listing stays small
  enough that the model still picks the right one.
- **Effort that follows risk.** The roadmap gives each phase a level: `small`, `normal` or `high`. A
  small phase skips discovery and the plan gate; a high-risk one gets the full set. Optional steps are
  chosen once per milestone. The scope,
  architecture and final security gates block at every level.
- **Resumable orchestration, and one home for each check.** `/dk:run --sleep` runs unattended through
  session boundaries, resuming from `.dk-state`, a ≤15-line marker file whose `next:` line points at
  the next action. `/dk:review:cycle` reviews the diff, fixes, and re-checks, in 3 rounds at most, and
  stops for you if a serious finding is still open. `/dk:verify:phase` then checks in one pass that
  the goal is met, the parts connect, requirements have tests and the running app works.
  `gate-automation` writes and runs Playwright/Maestro e2e coverage for changed flows, and
  `eval-planner`/`eval-auditor` score AI-phase evaluation coverage against the AI-SPEC.

## 60-second start

```bash
# in any Claude Code session
/plugin marketplace add seksheyb-claude/dev-kit
/plugin install dev-kit-core@dev-kit      # always
/plugin install dev-kit-backend@dev-kit   # plus the lanes this project needs
/plugin install dk@dev-kit                # install dk at USER level, always on

# dk has to exist before the project does
/dk:bootstrap:init myProject              # or --here, to adopt an existing repo
```

Then `cd myProject && claude`, and drive the pipeline: `/dk:run --manual` stops at every
step and shows you the command before it runs, `/dk:runbook` prints the whole map, and
`/dk:status` reports where an orchestrator-driven run left off. Full path, including
brownfield adoption: **[docs/guide/getting-started.md](docs/guide/getting-started.md)**.

**After updating the plugins** (`/plugin update`, `/reload-plugins`), run
`/dk:bootstrap:converge` in each project you have scaffolded. Projects created on 1.0.0 or
earlier vendored a copy of the complexity scorer and its config into `.claude/bin/`; a vendored
config takes precedence over the plugin's own, so a stale one silently pins scaffold-day
defaults. `--check` is read-only and reports per-file status; `--apply` fixes what is safe to fix
and stops on anything needing a decision.

## What's inside

| Plugin | Skills | Agents | Install when |
|---|---|---|---|
| **dev-kit-core** | 48 | 35 | Always — the pipeline spine, quality gates, and process skills every project needs regardless of stack |
| **dev-kit-backend** | 26 | — | Server-side work (Java, Python, Node, Go, Rust, PHP, Ruby, .NET, SQL) |
| **dev-kit-specialized** | 19 | — | Niche domains (embedded, games, Salesforce, blockchain, fintech, healthcare, legal, SEO) |
| **dev-kit-infra** | 14 | — | Infra-heavy work (K8s, Terraform, Docker, cloud, SRE, PowerShell) |
| **dev-kit-data-ai** | 13 | 4 | AI/data lanes (LLM apps, ML pipelines, RAG) — the only lane plugin with its own agents, for framework selection and evaluation design/audit |
| **dev-kit-web** | 11 | — | Web frontend (React, Next, Vue, Angular, TypeScript, Playwright) |
| **dev-kit-product** | 5 | — | Product analytics and compliance (A/B, cohorts, growth, GDPR, HIPAA) |
| **dev-kit-mobile** | 4 | — | Mobile (Flutter, React Native, Swift, Kotlin) |

Plus **`dk`**: 40 commands and the RUNBOOK, installed at user level rather than per
project. Lane presets: `LANE_A` web app → core + web + backend · `LANE_M` mobile → core +
mobile + backend · `LANE_B` SaaS → core + web + backend + product · `LANE_C` AI → + data-ai.
Every skill and agent is documented one by one in the
**[capability catalog](docs/catalog/README.md)**.

## The pipeline at a glance

Sixteen stages in three parts: A runs once per milestone, B repeats per phase, C closes the
milestone.

| Stages | What you get out of it |
|---|---|
| 0 Bootstrap | A project with governance, doc tiers and the milestone's options — or an existing repo adopted, with the SDD and ADRs it never wrote down recovered and a security baseline |
| 1–2 Requirements, architecture | An approved spec from one interview, then a technical design and its lane plugins, each past its own blocking gate |
| 3–4 Roadmap, design system | The milestone split into phases, researched first when the ground is new; a design system, established once ever |
| 5–7 Discover, plan | Discovery and plan checks sized to the phase's risk, then a wave/track plan |
| 8–9 Build, debug | The phase built by parallel tracks in worktrees, with failures root-caused and covered by regression tests |
| 10–11 Review, verify | One review, one fix pass and a re-check, 3 rounds at most; the phase goal verified in one pass and remaining gaps remediated |
| 12–13 Final review, ship | Security, UI, devex and compliance lanes cleared; a PR open and deliberately unmerged |
| 14–15 Document, deploy, close | Docs updated against the real diff and checked, then merge, deploy, SLO review, retrospective with measurements, and the milestone closed |

Stage-by-stage detail: **[docs/guide/pipeline.md](docs/guide/pipeline.md)**.

## Docs

| Doc | What it covers |
|---|---|
| [docs/guide/getting-started.md](docs/guide/getting-started.md) | Install, first run, greenfield and brownfield paths |
| [docs/guide/pipeline.md](docs/guide/pipeline.md) | What each of the 16 stages delivers, and its gates |
| [docs/guide/architecture.md](docs/guide/architecture.md) | Skills, agents, commands, model and effort, state files |
| [docs/catalog/README.md](docs/catalog/README.md) | Every skill and agent, by plugin and by role |
| [plugins/dk/RUNBOOK.md](plugins/dk/RUNBOOK.md) | The operational map — order, conditions, gates, loop structure |
| [CHANGELOG.md](CHANGELOG.md) | Release history; plugins version independently, so each entry lists what it publishes |

## License and attribution

[MIT](LICENSE). Upstream sources, and what was taken from each:
[ATTRIBUTION.md](ATTRIBUTION.md).
