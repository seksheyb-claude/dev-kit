---
name: ship
description: Ship a feature branch as a PR — merge the base, run tests, check that the diff was reviewed, verified and gated, bump the version, write the CHANGELOG, commit, push, and open or update the PR. Does not merge. Use when asked to "ship", "ship it", "create a PR", or "prepare this branch for merge".
---

# /ship

The outcome is an open PR or MR whose tests, review and gate records hold for the commits pushed. End with its URL. Ship never merges.

Run without asking for confirmation. Include uncommitted changes (unless Step 3 finds they came after the final gate), pick MICRO or PATCH yourself, write the changelog and commit messages from the diff. Stop only where a step says so. When nobody can answer (an unattended run), each question below is a **STOP**: report it and push nothing, except where the step names a default.

A re-run repeats every check. Only actions are skipped when already done: the version bump and the push. An existing PR is updated, not duplicated.

**GitHub.** Use `gh pr`. In a cloud session (`CLAUDE_CODE_REMOTE` is `true`), or where `gh pr` is refused, use the REST calls in `${CLAUDE_PLUGIN_ROOT}/references/github-rest.md` instead.

## Step 1: Base branch and merge

Base branch: the open PR or MR's target (`gh pr view --json baseRefName`, `glab mr view -F json`), else the remote's default branch. On the base or default branch, stop: ship from a feature branch.

```bash
git fetch origin <base> && git merge origin/<base> --no-edit
```

Compare against `origin/<base>` from here on; the local branch may be stale. Resolve simple conflicts (version, lockfiles, changelog order). If a conflict is complex or ambiguous, stop and show it.

If the diff adds a standalone artifact (CLI, library, tool) and no release or publish workflow exists, ask: add one now, record it in `docs/global/requirements/TODOS.md`, or confirm it is not needed.

## Step 2: Tests

Use the test command in CLAUDE.md's Testing section, else detect it. With no test framework, offer to set one up with a few tests for the riskiest changed code, or record that the user declined. If the diff touches prompt or LLM files and the project has evals, run the affected ones; a failing eval blocks like a failing test.

Run the full suite. For each failure:

- **In-branch** (the branch changed the test or the code it tests, or the failure traces to a branch change; also when in doubt): stop and fix before shipping.
- **Pre-existing:** ask — fix now in its own commit, add a P0 to `TODOS.md`, open an issue for the last author of the code under test, or skip and note it in the PR.

## Step 3: Review, final gate and verification records

Ship does not review or audit by itself. It checks that both happened for the commits it is about to push.

Run `review-coverage.mjs <base>` (a bare command; if missing, `<dev-kit-core>/scripts/review-coverage.mjs`). Do not judge coverage by eye. It prints JSON, and its header explains each field.

**Review.** The records must cover every commit from the merge base to `HEAD`. Changes to `.dk-state`, `docs/`, `wiki/`, the version and the changelog need no review.

- `uncovered` and `uncommitted` are empty → go on. The PR body names `records`.
- Otherwise → run the `dev-kit-core:code-review-gate` agent once, in single mode, with `diff_base` set to `reviewBase` and, on a milestone branch, `phase_dir` set to the last phase's folder so that the next run finds its record. Tell it which commits and files are not covered, and to review those and the code they touch. Outside the pipeline there are no records, so this reviews the whole branch.

Model and effort: agent defaults, adjusted for this phase's risk per ${CLAUDE_PLUGIN_ROOT}/references/model-routing.md.

An open P0 or P1, in `openFindings` or from this run, is a **STOP**: show it and ask. So is a reviewer that failed or did not finish; never count that as clean. List P2 and below in the PR body.

**Final gate.** Act on `finalGate.status`:

- `passed` → go on. The PR body names the record and any `waivers`.
- `none` → go on. This branch does not use the pipeline.
- `BLOCKER`, `missing` or `invalid` → **STOP**. Show the open threats, the failed lanes and the checks that did not run, or the reason.
- `stale` → **STOP**. Code changed after the gate: list `changed` and `uncommitted`, commit what is not committed, and say that `/dk:final:gate` must run on the new head.

**Verification.** For each phase on this branch, read the status in its `VERIFICATION.md`. `passed`, or `human_needed` with `result: passed` on every `human_verification` item → go on. `gaps_found`, or an item with any other result or none → **STOP** and ask: finish now, defer explicitly in the PR body, or drop. With no such file, the PR body says the work was not verified against a plan.

## Step 4: Version and changelog

Skip the version part if the project tracks none.

- Compare with `git show origin/<base>:VERSION` (and the manifest). Already bumped → check that VERSION and the manifest agree. A mismatch means they drifted (a partial merge, a failed release script, a revert or a manual edit): read `git log` for the last write to each and reconcile.
- MICRO or PATCH (fixes, small additions): pick it. MINOR (new capability, migration, new module, large diff) or MAJOR (breaking change or milestone): **ask**. Unattended, use MINOR for a milestone and say so in the PR body.
- Write VERSION and the manifest together.

Changelog: follow the file's format. Write one dated entry for the difference between base and branch, led by what users can now do, without internal history. Fold in unreleased branch entries. Every commit in `git log origin/<base>..HEAD` maps to a bullet.

If `docs/global/requirements/TODOS.md` exists, move items the diff clearly completes to `## Completed` with version and date. A TODOS problem never fails the ship.

## Step 5: Commit

Split uncommitted work into logical commits that each build on their own (`<type>: <summary>`), a unit with its tests. Version, changelog and TODOS go in the last one.

Do not squash, rebase or amend existing commits when Step 3 found review records, because the records name them; a milestone branch keeps its history. Without records, WIP checkpoint commits may be squashed, but `git reset --soft` only when every commit being reset is WIP.

## Step 6: Verify and push

If code changed since the Step 2 test run, run the tests again. Run the build if there is one. A failure stops the push.

Check the outgoing diff for keys, tokens and private keys. Then `git push -u origin <branch>`, unless `origin/<branch>` already equals `HEAD`. Never force push.

## Step 7: Open or update the PR

Title: `v<VERSION> <type>: <summary>` when a version is tracked, else `<type>: <summary>`. Regenerate the body from this run's results, except an existing `## Documentation` section, which `docs-update` wrote and the merge step reads: keep it as it is.

```
## Summary
<every substantive commit, grouped>

## Review
<Review: covered by <records> | run by ship over <range> — from Step 3>
<Final gate: passed at <sha>, with each waiver, who gave it and when | not used>
<open findings by severity, or "No open findings.">

## Verification
<each phase's status (reused from VERIFICATION.md) and deferred gaps; or "Not verified: no verification record.">

## TODOS
<completed items, or omit>

## Test plan
- [x] <suite>: N passed, 0 failed
```

Without working `gh` (including its REST calls) or `glab`, give the branch and remote URL for opening the PR in the web UI. Next: `/docs-update` while the PR is open, then `/land-and-deploy`.
