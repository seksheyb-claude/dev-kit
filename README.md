# dev-kit

DevKit is a Claude Code plugin marketplace. It has `dev-kit-core`, seven stack-lane plugins and `dk`,
the orchestration plugin. Together they hold 131 skills, 38 agents and 48 commands.

`dk` takes a project from an idea to a shipped milestone in 16 stages. Add the marketplace with
`/plugin marketplace add seksheyb-claude/dev-kit`.

DevKit merges work from six open-source libraries. See [ATTRIBUTION.md](ATTRIBUTION.md).

## What it adds to Claude Code

- **A staged pipeline with blocking gates.** The scope, architecture, plan and final gates stop the run
  on a bad or missing verdict, in every mode. The phase review also blocks.
- **A model and effort for each job.** Every agent file sets its own default. The phase's risk can raise
  or lower the effort by one step. A model or effort that you name wins.
- **Scored build tracks.** [Code](plugins/dk/scripts/complexity-score.mjs) turns the signals in a plan into
  a model and effort for each track.
- **Parallel work.** `/dk:build:waves` builds a phase in waves of subagents, each in its own git worktree.
- **Effort that follows risk.** Each phase is `small`, `normal` or `high`. Small phases skip discovery and
  the plan gate. The scope, architecture and final gates block at every level.
- **A separate check of the result.** `/dk:review:cycle` reviews and fixes the diff. `/dk:verify:phase`
  then checks that the phase reached its goal.
- **Resumable runs.** `/dk:run` writes its position to disk, so you can continue after a `/clear`.
- **A project vault.** `wiki/` keeps the reasoning behind decisions, bugs and dismissed findings.
- **Measurement.** Each verified phase records time, tokens, agents, findings and gaps.

## Quick start

```bash
# in any Claude Code session
/plugin marketplace add seksheyb-claude/dev-kit
/plugin install dev-kit-core@dev-kit      # always
/plugin install dev-kit-backend@dev-kit   # plus the lanes this project needs
/plugin install dk@dev-kit                # at user level

/dk:bootstrap:init myProject              # or --here, for an existing repo
```

Then run `cd myProject && claude`. Run `/dk:bootstrap:constitution v1`, then `/dk:run --manual`.
`/dk:runbook` prints every step. `/dk:status` shows where `/dk:run` stopped.

For the full path, including cloud sessions, read
**[docs/guide/getting-started.md](docs/guide/getting-started.md)**.

**After a plugin update**, update `dk` and `dev-kit-core` together. Then run `/dk:bootstrap:converge` in
each project that you set up before.

## What is inside

| Plugin | Skills | Agents | Install when |
|---|---|---|---|
| **dev-kit-core** | 39 | 34 | Always. It has the pipeline skills, gates and agents, and 8 commands |
| **dev-kit-backend** | 26 | 0 | Server-side work |
| **dev-kit-specialized** | 19 | 0 | Niche domains such as embedded, games, fintech or legal |
| **dev-kit-infra** | 14 | 0 | Cloud, containers, operations and Microsoft infrastructure |
| **dev-kit-data-ai** | 13 | 4 | Data, machine learning and LLM work |
| **dev-kit-web** | 11 | 0 | Web frontends |
| **dev-kit-product** | 5 | 0 | Product analytics and privacy compliance |
| **dev-kit-mobile** | 4 | 0 | Mobile apps |

**dk** adds 40 commands and the RUNBOOK. Install it at user level.

Common sets:

| Project | Plugins |
|---|---|
| Web app | core, web, backend |
| Mobile app | core, mobile, backend |
| SaaS | core, web, backend, product |
| AI product | the SaaS set and data-ai |

The [catalog](docs/catalog/README.md) has one entry for each skill, agent and command.

## The pipeline

Part A runs once per milestone. Part B runs once per phase. Part C closes the milestone.

| Stages | Result |
|---|---|
| 0 Bootstrap | A milestone branch, project rules and the milestone options |
| 1–2 Requirements, architecture | An approved spec and a design, each past a blocking gate |
| 3–4 Roadmap, design system | Phases with risk levels, and a design system for projects with a UI |
| 5–7 Discovery, plan | Discovery and plan checks sized to the risk, then a plan in waves |
| 8–9 Build, debug | Parallel tracks build the phase. Failures get a cause and a test |
| 10–11 Review, verify | At most 3 review rounds, then one verification pass |
| 12–13 Final gate, ship | Security and other checks, then an open PR |
| 14–15 Document, deploy, close | Docs, merge, deploy, operations checks and the retrospective |

For each stage, read **[docs/guide/pipeline.md](docs/guide/pipeline.md)**.

## Docs

| Doc | What it covers |
|---|---|
| [docs/guide/getting-started.md](docs/guide/getting-started.md) | Install, cloud use and first run |
| [docs/guide/pipeline.md](docs/guide/pipeline.md) | What each stage produces, and the gates |
| [docs/guide/architecture.md](docs/guide/architecture.md) | Skills, agents, commands, models and state |
| [docs/catalog/README.md](docs/catalog/README.md) | Every skill, agent and command |
| [plugins/dk/RUNBOOK.md](plugins/dk/RUNBOOK.md) | The order, conditions and gates |
| [CHANGELOG.md](CHANGELOG.md) | Release history |

## License

[MIT](LICENSE). See [ATTRIBUTION.md](ATTRIBUTION.md) for the upstream sources.
