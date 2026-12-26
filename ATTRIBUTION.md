# Attribution

dev-kit is a curated, merged derivative of six MIT-licensed open-source projects.
Original methodology and content credit belongs to the upstream authors; dev-kit's
contribution is selection, merging, de-duplication, and adaptation to a
skill/agent/command architecture with per-track model routing.

| Source | Author | License | What was derived, and where it is now |
|---|---|---|---|
| [superpowers](https://github.com/obra/superpowers) | Jesse Vincent (@obra) | MIT | Process skills. Brainstorming is now in `specify`. TDD is now in `testing`. `systematic-debugging`, `writing-plans`, `finishing-a-development-branch` and the code-review protocol remain. Verification, worktrees and parallel dispatch are now a few lines in `sprint-execution` and `/dk:build:adhoc` |
| [claude-skills](https://github.com/jeffallan/claude-skills) | @jeffallan | MIT | Domain knowledge packs, mostly in the lane plugins. `test-master` is now in `testing`. `security-reviewer` and `secure-code-guardian` are now in `cso` and `security-auditor` |
| [awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) | VoltAgent | MIT | Selected agents (`accessibility-tester`, `performance-engineer`, `dependency-manager`, `incident-responder`, `compliance-auditor`, `penetration-tester`, `market-researcher` lenses) and domain packs converted to skills |
| [spec-kit](https://github.com/github/spec-kit) | GitHub | MIT | `constitution`, `specify` (with clarify) and `analyze`. The spec coverage check from converge is now in the `verifier` agent |
| [gstack](https://github.com/garrytan/gstack) | Garry Tan (@garrytan) | MIT | `cso`, `ship`, `qa`, the design skills, `guard`, `diagram` and the plan review methods. The document skills are now in `docs-update`. Context save and restore are now in `session-handoff`. Learnings are now vault notes (`vault-save`, `vault-query`) |
| [get-shit-done](https://github.com/gsd-build/get-shit-done) | gsd-build | MIT | Lifecycle agents (planner, roadmapper, researchers, verifier, debugger, doc agents). The integration and test coverage checks are now in `verifier` |

All upstream LICENSE terms are preserved; see LICENSE.
