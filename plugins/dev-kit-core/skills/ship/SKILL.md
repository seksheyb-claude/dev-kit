---
name: ship
description: Fully automated ship workflow — merge base, run tests with failure triage, check that the diff was reviewed and verified, bump version, write the CHANGELOG, split bisectable commits, push, and create/update the PR. Non-interactive by default; the user says /ship and the next thing they see is the PR URL. Use when asked to "ship", "ship it", "create a PR", or "prepare this branch for merge".
---

# /ship — Fully Automated Ship Workflow

This is a **non-interactive, fully automated** workflow. Do NOT ask for confirmation at any step. The user said `/ship` which means DO IT. Run straight through and output the PR URL at the end.

**Only stop for:**
- On the base branch (abort)
- Merge conflicts that can't be auto-resolved
- In-branch test failures (pre-existing failures are triaged, not auto-blocking)
- Open P0/P1 review findings, or a verification record that is not `passed`
- MINOR or MAJOR version bump needed (ask)

**Never stop for:**
- Uncommitted changes (always include them)
- MICRO/PATCH version bump choice (auto-pick)
- CHANGELOG content (auto-generate from diff)
- Commit message approval (auto-commit)
- Multi-file changesets (auto-split into bisectable commits)

**Re-run behavior (idempotency):** re-running `/ship` means "run the whole checklist again." Every verification step runs on every invocation. Only *actions* are idempotent: skip the version bump if already bumped, skip the push if already pushed, update the PR body instead of creating a duplicate PR. Never skip a verification step because a prior run performed it.

## Step 0: Detect platform and base branch

Detect the git hosting platform from `git remote get-url origin`:
- URL contains "github.com" → **GitHub**; contains "gitlab" → **GitLab**
- Otherwise: `gh auth status` succeeds → GitHub (covers Enterprise); `glab auth status` succeeds → GitLab; neither → unknown (git-native commands only)

Determine the base branch (the branch the PR targets, or the repo default):
- **GitHub:** `gh pr view --json baseRefName -q .baseRefName`, else `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`
- **GitLab:** `glab mr view -F json` → `target_branch`, else `glab repo view -F json` → `default_branch`
- **Git-native fallback:** `git symbolic-ref refs/remotes/origin/HEAD | sed 's|refs/remotes/origin/||'`; else check `origin/main`, then `origin/master`; else `main`.

Print the detected base branch. Substitute it wherever the steps below say `<base>`.

## Step 1: Pre-flight

1. If on the base branch or the repo default branch, **abort**: "You're on the base branch. Ship from a feature branch."
2. `git status` — uncommitted changes are always included, no need to ask.
3. `git diff <base>...HEAD --stat` and `git log <base>..HEAD --oneline` to understand what's being shipped.
4. If the diff is >200 lines, note that an architecture-level review before shipping is recommended — but do not block. Step 4 checks that a review happened.
5. If the diff introduces a new standalone artifact (CLI binary, library package, tool — not a web service with existing deployment), check for a release/publish CI workflow (`.github/workflows/*release*`, `*publish*`, `*dist*`, or the GitLab CI equivalent). None found → ask: add a release workflow now, defer it as a `docs/global/requirements/TODOS.md` item, or confirm it's not needed (internal/web-only, existing deployment covers it). Workflow exists, or no new artifact detected → continue silently.

## Step 2: Merge the base branch (BEFORE tests)

```bash
git fetch origin <base> && git merge origin/<base> --no-edit
```

Auto-resolve simple conflicts (VERSION, lockfiles, CHANGELOG ordering). If conflicts are complex or ambiguous, **STOP** and show them. If already up to date, continue silently.

## Step 3: Run tests (on merged code)

Detect the test command: read CLAUDE.md's Testing section first; otherwise detect from the project (package.json scripts, Makefile, pytest/cargo/go conventions). If the project has no test framework, offer to bootstrap one (pick the ecosystem standard — vitest/jest for Node, pytest for Python, minitest/rspec for Ruby, stdlib for Go/Rust — install, configure, write 3-5 real tests for recently-changed high-risk code, add a CI workflow) or record the user's decline and continue without tests.

Run the full suite. **If any test fails, do NOT immediately stop — triage ownership first:**

1. **Classify each failure:** get the branch's changed files (`git diff <base>...HEAD --name-only`). A failure is **in-branch** if the failing test file or the code it tests was modified on this branch, or the failure traces to a branch change. Otherwise it's **likely pre-existing**. When ambiguous, default to in-branch — it's safer to stop the developer than to ship a broken test.
2. **In-branch failures: STOP.** These are your failures. Fix before shipping.
3. **Pre-existing failures:** ask the user — A) investigate and fix now (commit the fix separately: `fix: pre-existing test failure in <file>`), B) add as a P0 item to `docs/global/requirements/TODOS.md` and continue, C) create an issue assigned to whoever last touched the production code under test (`git log --format="%an" -1 -- <source-file>`), or D) skip and note it in the output.
4. After triage: any unfixed in-branch failure → **STOP**. All pre-existing failures handled → continue.

If the diff touches prompt/LLM files and the project has an eval suite, run the affected evals too — a failing eval blocks the same way a failing test does.

## Step 4: Check the review and verification records

Ship does not review or audit by itself. It checks that both happened for the commits it is about to push.

**Review.** Find the newest review record: `findings.json` under a phase's `reviews/` folder on this branch, or in single mode the `REVIEW.md` beside it. The commit it covers is the one it names, or, if it names none, the commit that added the record. Then list what landed after that commit, leaving out the base branch's own commits:

```bash
git log <reviewed>..HEAD --not origin/<base> --stat
```

Changes to docs, the version or the changelog need no review. Code from anywhere else does, including Step 2 conflict resolutions and Step 3 fixes.

- **Everything covered** → go on. The PR body names the record and the commit.
- **Some code not covered** → run `code-review-gate` once, in single mode, with `diff_base` set to the reviewed commit.
- **No record, or its commit cannot be established** → run it once with `diff_base` set to the merge base with `<base>`. This is the normal case outside the pipeline.

Before that dispatch, route the `code-review-gate` role per references/model-routing.md § The routing step: surface "agent", profile `review`, `--caller ship`.

An open P0 or P1, in the record or from this run, is a **STOP**: show it and ask. So is a reviewer that failed or did not finish; never count that as clean. List P2 and below in the PR body.

**Verification.** For each phase on this branch, read the status in its `VERIFICATION.md`. `passed`, or `human_needed` with every item confirmed, → go on. `gaps_found` or unconfirmed items → **STOP** and ask: finish now, defer explicitly in the PR body, or drop. With no such file, the PR body says the work was not verified against a plan.

## Step 5: Version bump (auto-decide)

If the project keeps a VERSION file and/or a version field in its manifest (package.json etc.):

1. **Classify state:** compare the branch's VERSION against `<base>`'s (`git show origin/<base>:VERSION`). Already bumped → skip the bump but verify VERSION and manifest agree; a mismatch means the two drifted (a partial merge, a failed release script, a revert, or a manual edit) — check `git log` for the last write to each and reconcile before continuing.
2. **Decide the bump level from the diff:** MICRO/PATCH — bug fixes, small additive changes (auto-pick). MINOR — new capability, migration, new module, or a large diff (**ASK**). MAJOR — breaking changes or milestones (**ASK**). The level communicates what kind of release this is; don't undersell a big diff as a PATCH.
3. **Write the bump** to VERSION and the manifest together — never just one of them.

Projects with no version tracking: skip this step silently.

## Step 6: CHANGELOG (auto-generate)

1. Read the CHANGELOG header to learn the format.
2. **Enumerate every commit on the branch:** `git log <base>..HEAD --oneline`. This list is your checklist.
3. **Read the full diff** (`git diff <base>...HEAD`) to see what each commit actually changed.
4. **Group commits by theme** (features, performance, fixes, cleanup, infrastructure, refactoring) before writing.
5. **Write one unified entry** for the new version, dated today. If earlier branch-internal entries exist that never landed on the base branch, collapse them into this one — readers see one release, not a branch diary. Sections: `### Added` / `### Changed` / `### Fixed` / `### Removed`.
6. **Voice:** lead with what the user can now DO that they couldn't before. Plain language, not implementation details. Never mention internal tracking, branch history, or mid-branch fixes — the entry is the diff between base and this branch, not how the branch got there.
7. **Cross-check:** every commit from step 2 must map to at least one bullet. Do NOT ask the user to describe changes — infer from the diff.

## Step 7: TODOS.md (auto-update)

If the repo keeps a `docs/global/requirements/TODOS.md`, cross-reference it against the diff and commit messages. Mark items complete only with clear evidence in the diff (be conservative), move them to a `## Completed` section with the version and date, and summarize (`N items marked complete, M remaining`). Missing or disorganized file → offer once to create/reorganize, otherwise skip. Never fail the ship over a TODOS write error.

## Step 8: Commit (bisectable chunks)

**Goal:** small, logical commits that work with `git bisect` and make the history readable.

1. Group changes into logical commits — one coherent change each, not one file each.
2. **Ordering:** infrastructure (migrations, config, routes) → models/services (+ their tests) → controllers/views/components (+ their tests) → VERSION + CHANGELOG + `docs/global/requirements/TODOS.md` always in the final commit.
3. A unit and its test file go in the same commit. Migrations get their own commit or ride with the model they support. Diffs under ~50 lines across <4 files can be a single commit.
4. **Each commit must be independently valid** — no broken imports, no references to code that doesn't exist yet.
5. Messages: `<type>: <summary>` (feat/fix/chore/refactor/docs/test) plus a brief body. The final version-bump commit carries the version tag.

If the branch contains WIP checkpoint commits, squash them into their logical commits first — but NEVER `git reset --soft` past non-WIP commits (that destroys landed work); only reset-soft when the branch is verified to be all-WIP.

## Step 9: Verification Gate

**IRON LAW: no completion claims without fresh verification evidence.**

1. If ANY code changed after Step 3's test run (review or conflict fixes), re-run the test suite and paste fresh output. Stale output is not acceptable.
2. If the project has a build step, run it.
3. Rationalization prevention: "should work now" → RUN IT. "I'm confident" → confidence is not evidence. "I tested earlier" → code changed since then. "It's trivial" → trivial changes break production.

Tests fail here → **STOP**, do not push. Fix and return to Step 3.

## Step 10: Push

Idempotency check: compare `git rev-parse HEAD` with `git rev-parse origin/<branch>` after a fetch. Already pushed → skip. Otherwise `git push -u origin <branch>`. Never force push.

Before pushing, eyeball the outgoing diff for credentials (API keys, tokens, private keys) — a leaked secret in a pushed commit is an incident, not a cleanup. (Requires wiring for automated scanning: gitleaks or a pre-push hook.)

**You are NOT done** — PR creation is a mandatory final step.

## Step 11: Create or update the PR/MR

Check for an existing open PR/MR (`gh pr view` / `glab mr view`). If one exists, **update** its body — always regenerated from this run's fresh results, never reused stale content. If none exists, create it (`gh pr create --base <base>` / `glab mr create -b <base>`).

**Title format:** `v<VERSION> <type>: <summary>` when the project tracks a version (version first, always), else `<type>: <summary>`.

**Body sections:**

```
## Summary
<group every substantive commit into logical sections; enumerate git log <base>..HEAD
 and check every commit is represented — the version-bump commit excepted>

## Review
<Review: covered by <record> at <commit> | run by ship over <range> | stopped — from Step 4>
<open findings by severity, or "No open findings.">

## Verification
<each phase's VERIFICATION.md status (reused from VERIFICATION.md), deferred gaps listed; or "Not verified: no verification record.">

## TODOS
<completed items with version, or omit>

## Test plan
- [x] <suite>: N passed, 0 failed
```

If neither `gh` nor `glab` is available: print the branch name and remote URL and tell the user to open the PR via the web UI — the code is pushed and ready.

**Output the PR/MR URL.** Use `/land-and-deploy` next to merge the PR, deploy the changes, and verify production health.

## Important Rules

- **Never skip tests.** If tests fail (in-branch), stop.
- **Never force push.**
- **Never ask for trivial confirmations** ("ready to push?", "create PR?"). DO stop for MINOR/MAJOR bumps and review findings that need judgment.
- **Split commits for bisectability** — each commit = one logical change.
- **TODOS completion detection must be conservative.**
- **Never push without fresh verification evidence.**
- **Never commit failing tests.**
- **The goal:** the user says `/ship`, the next thing they see is the PR URL.
