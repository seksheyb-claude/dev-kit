# Referencing a plugin's files from a consuming project

Dev-kit ships as nine plugins. Its assets constantly need to reach files that live in a *different*
plugin than the one being read — `dev-kit-core`'s `gate-plan-review` runs `dk`'s complexity scorer,
and `dk`'s commands run `dev-kit-core`'s workflow scripts. This file is the
one convention for doing that. Every executable and every script path in the corpus resolves through
one of the three forms below.

## What does not work, and why

| Form | Why it fails |
|---|---|
| `node plugins/dk/scripts/complexity-score.mjs` | Repo-relative. `plugins/` exists in the dev-kit repo and nowhere else. Works when you test from inside dev-kit, which is exactly why it survived. |
| `${CLAUDE_PLUGIN_ROOT}/…` from another plugin | Resolves to the **referencing** plugin's root. A `dev-kit-core` agent cannot name `dk/scripts/` with it. |
| `~/.claude/plugins/cache/dev-kit/dk/1.0.0/scripts/…` | The install path is version-stamped and replaced on every update. Hardcoding it goes stale silently. |
| `node .claude/bin/complexity-score.mjs` | A copy vendored into the consuming project. Stale by construction, and the copy overrides the plugin's own — the failure mode that motivated this file. See `dk`'s `bootstrap/converge` command. |

`node <name>` is worth calling out on its own: `node` resolves its script argument against the
**cwd**, never `PATH`. `node complexity-score.mjs` fails everywhere the cwd is not the plugin's `scripts/`.
Drop the `node`.

## Form 1 — executables: invoke as a bare command

`dk` and `dev-kit-core` each have a `SessionStart` hook that appends their `scripts/` directory to the
Bash tool's `PATH`, through `$CLAUDE_ENV_FILE`. The folder is not named `bin/` because claude.ai and
Cowork do not install a plugin that has a top-level `bin/`. Files there are
invokable as bare commands in any Bash tool call, from any cwd, from any plugin's agent, skill or
command, with no interpolation and nothing vendored into the project.

```bash
complexity-score.mjs "$plan_path" --gate --json
```

This is the default form. Prefer it for anything that can be an executable.

What it costs: the file must carry a `#!` line and the executable bit, and it must keep its exact
name — the name *is* the interface. `plugins/dk/scripts/tests/plugin-path-resolution.test.sh` asserts
both for every executable the corpus invokes.

What it requires: the plugin that ships the executable must be **enabled**, and its start-up hook
must have run in this session. `complexity-score.mjs` lives in `dk`, so a
`dev-kit-core` asset that calls it needs `dk` enabled — which every `/dk:*` pipeline step already
does by construction. A missing command surfaces as exit `127` / an empty `command -v`. The remedy is
to check that the plugin is enabled and start a new session, never to copy the file into the repo.

## Form 2 — non-executable files: resolve the plugin root first

A reference doc, or a workflow script handed to `Workflow({ scriptPath })`, needs a real filesystem
path. `PATH` cannot supply one, so each plugin ships a tiny executable that prints its own installed
root — reachable by Form 1, and answering the one question `PATH` cannot.

```bash
dev-kit-core-root            # -> /…/plugins/cache/dev-kit/dev-kit-core/<version>
```

Wherever this corpus writes the placeholder `<dev-kit-core>`, that is what it means:

```js
Workflow({ scriptPath: "$(dev-kit-core-root)/references/workflows/plan-review.workflow.mjs", args })
```

Run the helper and substitute the value; do not pass the literal `$(…)` string through to a tool
that does not run a shell.

`Workflow` loads only a script that the session may read. The scaffolded rule `Read(~/.claude/plugins/**)` covers
an installed plugin in a trusted project. If the tool refuses the path (a plugin from `--plugin-dir`, an untrusted
folder), copy the script unchanged to `docs/state/tmp/`, which git ignores, and run the copy.

## Agents: `<plugin>:<name>`

A plugin's agent starts only under its full name, such as `dev-kit-core:verifier`, in an `Agent` call and in a
workflow script. Prose in this corpus may use the short name; the call may not. The scripts in
`references/workflows/` add the prefix themselves, so their arguments and `routing` keys take short names.

## Form 3 — same-plugin files: `${CLAUDE_PLUGIN_ROOT}/…`

Claude Code replaces `${CLAUDE_PLUGIN_ROOT}` with the real path in agent, skill and command text. A bare
`references/…` path in an agent or command resolves against the project instead, and the file is not
found.

```
${CLAUDE_PLUGIN_ROOT}/references/doc-sitemap.md
references/interview.md             <- only in a SKILL.md, for a file in that skill's own folder
dev-kit-core:writing-plans          <- a skill, by id; an agent that always needs one lists it in `skills:`
```

From another plugin, use Form 2: `$(dev-kit-core-root)/references/model-routing.md`. The variable is not
replaced in files that Claude opens itself, such as a reference that names another reference.

Reading plugin files needs permission outside auto mode. The scaffolded `settings.json` allows
`Read(~/.claude/plugins/**)`.

## Which plugin a skill goes in

Each capability has one home. A skill that several lanes or the pipeline use goes in `dev-kit-core`; a
lane-specific one goes in its lane plugin. A skill that belongs to one project goes in that project's
`.claude/skills/`. Write skills with Anthropic's `skill-creator`.

## Where a repo-relative `plugins/…` path is still correct

Prose that documents dev-kit's own source layout — `README.md`, `docs/`, "the shipped config lives
at `plugins/dk/scripts/complexity.config.json`" — is describing the repository, not telling an agent
what to run. Those stay. The test above only scans **invocation** and **scriptPath** sites.
