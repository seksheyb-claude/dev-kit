---
name: legacy-modernizer
description: Use when planning how to modernise or migrate an existing codebase — framework or language upgrade, strangler fig, branch by abstraction, splitting a monolith, moving data.
license: MIT
---

# Legacy Modernizer

The outcome is a migration strategy the team can follow phase by phase with the system still running. When asked to assess and plan, as `/dk:bootstrap:intake` does, change no code.

Record the strategy as an ADR: the approach and the alternatives rejected (including doing nothing and rewriting), the phases, and for each phase what it delivers, how behaviour is verified, the rollback trigger, and when the old path is deleted.

- No big-bang rewrite. Move in slices behind a facade or abstraction, with a flag to switch back.
- Characterise current behaviour, bugs included, before changing it.
- Upgrade one major version at a time where the vendor says so, and use its codemod first (for example OpenRewrite for Java, Rector for PHP).

## Traps

- List the consumers you cannot see in the code: scheduled jobs, reports reading the database, file drops, partners.
- Dual writes drift. Prefer change data capture or an outbox, and reconcile before switching reads.
- Schema changes go expand, migrate, contract, and each deploy works with the previous version of the code.
- Rollback after new data is written in the new shape needs a path back for that data; if there is none, say the step is one-way.
