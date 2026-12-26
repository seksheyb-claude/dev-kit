---
description: Set up scheduled cloud maintenance — Sonar trend, health, dead code, flaky tests, docs drift.
gate: operator
asks: "Do you want to set up or change a scheduled maintenance task for this repository?"
---
Set up cloud scheduled tasks from the prompts in `${CLAUDE_PLUGIN_ROOT}/routines/`; its `README.md`
holds the schedules, settings and prerequisites.

Ask which of `sonar`, `health`, `dead-code`, `flaky-tests` and `docs-drift` I want, and check `/schedule list`
so an existing one is updated, not duplicated. Then, one at a time: fill in its settings (never ask
for or write a token), show me the final prompt, schedule, repository and environment needs, and say
that its runs count towards my plan's usage. Create it with `/schedule` only after I say yes to that
one; a yes for one covers no other. Where `/schedule` is unavailable, give me the filled prompt to
paste at claude.ai/code/routines. Keep the filled-in values out of the repository.
