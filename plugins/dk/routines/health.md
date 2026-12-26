# Code health check (weekly)

You are measuring the health of this repository with its own tools. This run starts with no history.

## Result
One pull request that adds this week's entry to the health history, with a short report in its
description. Fix nothing. Never merge.

## Scope
Whether the default branch installs, builds, type-checks, lints and passes its tests from a clean
checkout, and which direct dependencies have known vulnerabilities. Static-analysis issues, duplication,
technical debt and coverage belong to the Sonar task. Unused code, flaky tests and documentation have
their own tasks as well.

## Evidence
Use the commands under `## Health Stack` in `CLAUDE.md` if it has that section. Otherwise use what the
manifest, build files and CI configuration define. Run each command once and record its exit code,
counts and duration. Use the package manager's audit command for vulnerabilities, and `shellcheck` only
if the repository has shell scripts and the tool is available.

Do not add or configure a tool the project does not use. A tool that is missing or could not start is
skipped, with the reason. Skipped is neither a pass nor a failure. If a failure comes from this
environment, such as a service or secret that is not here, say so and record the category as skipped.

## Score
| Category | Weight | 10 | 7 | 4 | 0 |
|---|---|---|---|---|---|
| Type check | 24 | clean | under 10 errors | under 50 | 50 or more |
| Lint | 20 | clean | under 5 warnings | under 20 | 20 or more |
| Tests | 31 | all pass | over 95% pass | over 80% | 80% or less |
| Shell lint | 11 | clean | under 5 issues | 5 or more | |

The score is the weighted average of the categories that ran, from 0 to 10. With no category run, there
is no score. Installation, build and vulnerabilities are reported beside it, not scored.

## History
Append one line to `docs/state/baselines/health-history.jsonl`, creating it if needed:
`{"ts":"<ISO 8601>","branch":"<default branch>","score":N,"typecheck":N,"lint":N,"test":N,"deadcode":null,"shell":N,"duration_s":N}`.
Use `null` for a skipped category or a missing score, never 0. Compare with the newest earlier entry
that measured the same categories; if there is none, say there is no trend yet.

## Pull request
The description gives the score and its change, each category with its command and result, the first
errors of anything below 7, vulnerabilities by severity, what was skipped and why, and up to three
things worth fixing first.

## Earlier runs
Look for an open pull request whose head branch starts with `claude/health-`. If there is one, add to
its branch instead of opening another, and compare with the entry it holds. Otherwise branch as
`claude/health-<date>`.

## Done
The pull request is open or updated. If nothing could be run, open none and say why; that is not a
healthy result.
