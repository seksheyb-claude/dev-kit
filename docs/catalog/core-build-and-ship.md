# Core: build, security and release

All entries are in `dev-kit-core`. Agents show their default model and effort.

## Build, review and verify

### Skills

- **`sprint-execution`**: Builds a plan in waves of parallel tracks, one git worktree each.
- **`bugfix-wave`**: Fixes a list of bugs in parallel tracks and merges them into the source branch.
- **`systematic-debugging`**: Finds the cause of a bug, fixes it and proves the fix with a test.
- **`testing`**: Says when to write the test first, what to mock and how to read a failing test.
- **`refactoring-specialist`**: Changes code structure and keeps behaviour the same, proved by tests.
- **`fullstack-guardian`**: Keeps the contract and security consistent when one feature spans front and back end.
- **`code-review-protocol`**: Runs the phase review rounds, the triage and the stop rules.
- **`verify-app`**: Runs the real app, tries the change and tries to break it.
- **`devex-review`**: Uses the product as a new developer would, and returns a scorecard and verdict.
- **`finishing-a-development-branch`**: Asks whether to merge, open a PR, keep or discard a finished branch.
- **`guard`**: Safety mode. Warns before destructive commands and can limit edits to one folder.
- **`session-handoff`**: Saves or loads unfinished work outside the pipeline, for a new session.
- **`vault-save`**: Writes a short note on the reasoning behind a piece of work into `wiki/`.
- **`vault-query`**: Finds past decisions, diagnoses and dismissed findings in `wiki/`.

### Agents

- **`code-review-gate`** (opus, medium): Reviews a diff for bugs and security problems that can really fail.
- **`debugger`** (opus, medium): Investigates a bug with a session file, checkpoints and a fixed report.
- **`verifier`** (opus, medium): Checks goal, connections, requirements, tests and the running app. Writes `VERIFICATION.md`.
- **`qa`** (sonnet, medium): Tests a web app in a browser, then fixes the bugs or only reports them.
- **`gate-automation`** (sonnet, medium): Writes and runs Playwright or Maestro tests for changed user flows.
- **`performance-engineer`** (opus, medium): Profiles the system, finds bottlenecks and checks the gains.
- **`health-reporter`** (haiku, low): Scores type checks, lint, tests, dead code and shell lint. Changes nothing.

## Security and compliance

### Skills

- **`cso`**: Audits a repo or branch and reports only findings with a proven exploit path.

### Agents

- **`security-auditor`** (opus, medium): Checks that each declared threat is handled in the code. Writes the phase `SECURITY.md`.
- **`penetration-tester`** (opus, medium): Proves vulnerabilities by safe exploitation. Needs written authorization.
- **`compliance-auditor`** (opus, medium): Maps GDPR, HIPAA, PCI DSS, SOC 2 and similar rules to controls and gaps.
- **`dependency-manager`** (sonnet, medium): Checks dependencies for vulnerabilities, conflicts and license problems.

## Docs, release and operations

### Skills

- **`ship`**: Merges the base, runs tests, checks the review records and opens the PR. Does not merge.
- **`land-and-deploy`**: Merges after your yes, deploys, checks production and offers a revert.
- **`docs-update`**: Updates documentation to match the code and checks its claims.
- **`code-documenter`**: Writes docstrings, API docs and guides in the project's own format.

### Agents

- **`doc-verifier`** (sonnet, low): Checks the factual claims of one document against the codebase.
- **`incident-responder`** (opus, medium): Handles a live incident and writes the postmortem.
- **`retro`** (sonnet, low): Writes a retrospective from git history.
