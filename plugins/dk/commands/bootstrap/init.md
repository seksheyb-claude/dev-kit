---
description: Stand up a new dev-kit project (or adopt an existing repo) — writes CLAUDE.md, .gitignore, .claude/settings.json, docs/SITEMAP.md, the three doc tiers and the wiki/ vault.
argument-hint: "<projectName> | --here"
gate: always
---
`${CLAUDE_PLUGIN_ROOT}/references/scaffold-contract.md` is the contract for what lands in a project and on what
terms — read it first and follow its rules, reporting which one you applied per file.

Scaffold from `${CLAUDE_PLUGIN_ROOT}/templates/`. Parse `$ARGUMENTS` as the project name, or `--here` to adopt the
current repo in place. Create the directory unless `--here`, then write the templates (write-once) and copy
`${CLAUDE_PLUGIN_ROOT}/hooks/dk-context.js` with `${CLAUDE_PLUGIN_ROOT}/hooks/lib/dk-common.js` to `.claude/hooks/`
as a set (refreshed every run). Then run `dk-vault.mjs init --root <project directory>`, which creates `wiki/` if
it is absent.

Copy nothing into `.claude/bin/` and never seed `complexity.config.json`. If the repo you are adopting already has
either, leave them and point the operator at `/dk:bootstrap:converge`.

Only `dev-kit-core` is on; step 2 enables the stack lanes. With `--here` in a repo that has code, also enable
`dev-kit-backend` now: intake uses it, and a plugin loads only in a new session. If the project has no commits yet,
`git init` if needed and commit the scaffold; otherwise leave it for the constitution step to commit.
