---
name: devex-review
description: Live developer-experience audit that uses the product as a new developer would — follows the docs, times the way to hello world, runs the CLI, triggers errors, measures the build loop — and returns a scorecard and a ship verdict. Use when asked to "test the DX", for a "DX audit" or "developer experience review", to "try the onboarding", or after shipping a developer-facing feature.
---

# DevEx review: live audit

Use the product as a developer who has never seen it, and report what happened. Run once per milestone, when
the way in is stable. Measure; do not guess.

**Read-only.** Change no source, config, docs or dependencies, and commit nothing. Install and build in a
temporary copy outside the repo. Fixes are recommendations.

Read `${CLAUDE_PLUGIN_ROOT}/references/dx-scorecard.md` first: it holds the dimensions, scores, TTHW tiers,
severities and verdict rules. If a phase of this milestone has a
`docs/milestones/<M>/phases/*/reviews/*.devex-review.md`, take its persona, TTHW target and DX debt as the
promise, and say how much of it is there.

## Step 0: Target discovery

Find the project and docs URLs, the install command and the getting-started steps in `CLAUDE.md`, the README
and the package manifest. If a URL is missing, ask for it. If nobody can answer, mark what depends on it
COULD NOT DETERMINE.

## The audit

- **Getting Started:** follow the instructions exactly as written and record each step, its time, its
  friction and the output. The total is the TTHW.
- **API/CLI/SDK:** run `--help`, use the main commands or calls, and check that names are consistent.
- **Error Messages:** cause real errors: missing arguments, an invalid flag, bad input, a wrong key, a 404.
- **Documentation:** look up three things a developer would need. Run the examples as pasted.
- **Upgrade Path:** the changelog, migration notes and deprecation warnings.
- **Dev Environment:** setup steps, CI, types, test helpers.
- **Community:** links, issue templates, how fast questions are answered.
- **DX Measurement:** feedback channels and analytics.
- **Inner Loop / Workflow:** time a full build, a rebuild after a one-line change, and the test suite. The
  targets are 30 seconds for a build, 100 ms for a hot reload and 2 minutes for the tests. Look for missing
  caching, flaky tests, noisy lint rules, and manual steps that should be one command. Put the largest delay
  first, with the expected gain.

Email verification, sign-in with real credentials and editor integration cannot be tested here.

## Scorecard

One row for each of the nine dimensions, with the names above: Dimension, Score, Evidence, Method. Then the
TTHW (minutes, steps, tier) and the overall DX score. Method is one of:

| Method | Means |
|---|---|
| `TESTED` | You ran it. Quote the output or show a screenshot |
| `PARTIAL` | You ran part of it. Say which |
| `INFERRED` | Judged from files. Cite them |
| `COULD NOT DETERMINE` | Neither was possible. Mark the Score cell as `N/A` |

## Gate Verdict

This is a ship gate. APPROVE and APPROVE-WITH-CHANGES pass, and the open MAJOR and MINOR items become
follow-ups. REVISE fails: do not ship until every BLOCKER is fixed and this audit has been run again.
The completeness score is the overall DX score.

## Next Steps

- The fixes, ordered by effect on adoption against effort, each tagged with its severity (**BLOCKER** / **MAJOR** / **MINOR**)
- The one magical-moment opportunity, if you found one
