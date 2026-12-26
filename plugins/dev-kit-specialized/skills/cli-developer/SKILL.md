---
name: cli-developer
description: "Use for command-line tools: command and flag design, argument parsing, prompts, shell completion and distribution."
license: MIT
---

# CLI Developer

- Commander 15 is ESM-only and needs Node 22.12+; Commander 14 gets security fixes until May 2027.
- Data goes to stdout, diagnostics and progress to stderr; non-zero exit on failure.
- No colour or prompts when not a TTY; every prompt has a flag or environment variable so CI can run it.
- Renaming a flag or subcommand is a breaking change.

For build tools and distribution see `devtools-engineer`.

If `docs/global/project/constitution.md` declares Test-First, load `dev-kit-core:testing` and follow its red-green order.
