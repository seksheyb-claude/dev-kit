# Getting started

This guide covers install, cloud sessions, a new project, an existing repo and a first run.

## 1. What you need

- **Claude Code**, version 2.1.292 or later. Older versions cannot set effort on an agent call.
- **git**.
- **Node.js**. The `dk` scripts and the status line run on it.
- A GitHub repo and the `gh` CLI, or GitLab and `glab`, for the ship steps.

## 2. Install on your machine

```bash
# in any Claude Code session
/plugin marketplace add seksheyb-claude/dev-kit
/plugin install dev-kit-core@dev-kit      # always
/plugin install dev-kit-backend@dev-kit   # plus the lanes this project needs
/plugin install dk@dev-kit                # at user level
```

Install `dk` at user level, because it creates projects before they have any settings.

| Project | Plugins |
|---|---|
| Web app | `dev-kit-core`, `dev-kit-web`, `dev-kit-backend` |
| Mobile app | `dev-kit-core`, `dev-kit-mobile`, `dev-kit-backend` |
| SaaS | `dev-kit-core`, `dev-kit-web`, `dev-kit-backend`, `dev-kit-product` |
| AI product | the SaaS set and `dev-kit-data-ai` |

You do not have to choose all lanes now. Stage 2, `/dk:arch:design`, enables the lanes that your design
needs. It always enables `dev-kit-infra`. It enables `dev-kit-product` when the `product-loop` option is on.
`dev-kit-specialized` is for niche domains.

### Without a terminal session (`claude -p`)

- `claude -p` ends background agents 10 minutes after the last turn. Set
  `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS=0` to let builders and reviewers finish.
- The `permissions.allow` list in a project's settings is ignored until you trust the folder. Open `claude` there
  once and accept.

## 3. Use DevKit in the cloud

A cloud session does not add a marketplace that a repo's settings list. Add the plugins to your
claude.ai account instead:

1. Open <https://claude.ai/customize/plugins>.
2. Add the marketplace `seksheyb-claude/dev-kit`.
3. Add `dk`, `dev-kit-core` and the lane plugins that you need.
4. Start a new cloud session.

Also note:

- Add each new lane to your account, then start a new session. The project settings alone are not enough.
- `/schedule` does not work inside a cloud session. Create scheduled tasks at
  <https://claude.ai/code/routines>.
- Files under `~/.claude` are lost when the container is replaced. Commit and push your work.

This cloud path has not had a live test yet.

## 4. A new project

```bash
/dk:bootstrap:init myProject
cd myProject && claude      # a new session, so that the enabled plugins load
```

`init` writes `CLAUDE.md`, `.gitignore`, `.claude/settings.json`, `docs/SITEMAP.md`, the document folders
and the `wiki/` vault. It does not overwrite your files. It copies only the status line script to
`.claude/hooks/`. It enables only `dev-kit-core`.

Then run:

```bash
/dk:bootstrap:constitution v1
```

## 5. The milestone branch

`constitution` creates the branch `milestone/<M>`, for example `milestone/v1`. All work up to the merge
happens there, in your main working tree. Only build and fix tracks use worktrees. Each step commits the
documents that it wrote.

After the merge, the last records go on `milestone/<M>-close`. That branch reaches the default branch
through one small PR.

## 6. Milestone options

`constitution` asks once, in one message, which optional steps you want. It writes the answers to
`docs/milestones/<M>/OPTIONS.md`.

| Option | Values | What it controls |
|---|---|---|
| `market` | `on`, `off` | Market research before the scope gate |
| `premortem` | `on`, `off` | A pre-mortem of the spec |
| `product-loop` | `on`, `off` | A check of assumptions against usage data |
| `followups` | `on`, `off` | Turning repeated work into a skill, and a failure rehearsal |
| `graph` | `on`, `off`, `compare` | The code graph. `compare` alternates it over the phases that are not `small`, to measure its effect. A `small` phase never uses it |

If an answer is missing, the matching step asks you. A missing `graph` counts as `off`. A command that you
type yourself always runs. The code graph needs the `graphify` program, which the skill installs.

It also asks whether CI should run your tests on every PR, and which remote the project uses. Without a remote, the
ship step cannot open a PR.

## 7. A first run in manual mode

```bash
/dk:run --manual
```

Manual mode stops before every step. It shows the command, its text and its gate. You answer `run`, `skip`,
`edit` or `stop`. If it offers a step that you already did, such as `init`, answer `skip`.

A typical start:

1. `/dk:requirements:specify` asks you about the idea. It ends when you approve the spec.
2. `/dk:requirements:scope-gate` judges the spec. On `REVISE` or `BLOCKER`, fix the spec and run it again.
3. `/dk:arch:design` writes the design and enables lane plugins.
4. `/dk:arch:gate` judges the design. On `UNSOUND`, fix the design and run it again.
5. The run stops at a session boundary. Run `/clear`, or start a new session if a plugin was enabled.
   Then run `/dk:run` again.

Other ways to drive the pipeline:

| Command | What it does |
|---|---|
| `/dk:runbook` | Prints every step and its condition |
| `/dk:status` | Shows where `/dk:run` stopped |
| `/dk:run --auto` | Stops where your judgment is needed, on halting verdicts and at session boundaries |
| `/dk:run --sleep` | Takes your answers from `.claude/dk-policy.yml`. Stops when an answer is missing |

The policy file format is in the [state contract](../../plugins/dk/references/state-contract.md). You can
also type each command yourself. Commands that you type write no run state; `/dk:run` and `/dk:status` then go by the
documents, the branch and the PR.

## 8. An existing repo

```bash
cd existing-repo && claude
/dk:bootstrap:init --here
# start a new session
/dk:bootstrap:constitution v1
/dk:bootstrap:intake v1
```

`init --here` also enables `dev-kit-backend` when the repo has code, because `intake` needs it.

| `intake` part | When | What it does |
|---|---|---|
| Code | Code with no design document | Recovers a design, decision records and requirements, then plans a migration |
| Documents | ADRs, PRDs or specs in other places | Classifies them, merges them and reports conflicts |
| Baseline | The repo has code | Builds the code graph if the option is on, then runs one full security audit |

`intake` plans; it does not build. It runs once per repo.

## 9. Gates on each phase

`/dk:plan:gate` runs on `normal` and `high` phases. Wave 1 starts only on `gate_passed: true`. It checks each
track's model and effort against the plan's signals. A track set below the computed level fails the gate.

`/dk:review:cycle` also blocks. `/dk:verify:phase` returns `passed`, `gaps_found` or `human_needed`.
`human_needed` is never a pass. Checks that only you can do, such as a look on a real phone, are collected and asked
once, before the final gate. Only a check that a later phase depends on stops the run earlier.

## 10. Where files go

The project's `docs/SITEMAP.md` gives the path of every document.

- `docs/global/`: documents for the whole project, such as the design and decision records.
- `docs/milestones/<M>/`: the roadmap, specs, reports and phase folders of one milestone.
- `docs/state/`: the position of a run, the journal, the code graph, measurements and scratch files.
- `wiki/`: short notes on the reasoning behind the work.

Next, read [the pipeline](pipeline.md) and [the architecture](architecture.md).
