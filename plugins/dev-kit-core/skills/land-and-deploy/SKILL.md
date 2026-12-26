---
name: land-and-deploy
description: Merge a PR, wait for CI and the deploy, and check production health — with a readiness report and a yes before the merge, and a revert offered on failure. Use when asked to "land", "merge and deploy", "deploy this PR", "take this to production", or "set up deploys".
---

# /land-and-deploy

The outcome is the PR merged, deployed and checked in production, with a clear verdict. It starts where `ship` stops. Arguments, all optional: a PR number and a URL to verify.

## Approvals

Ask before: writing first-run deploy setup, the merge (Step 3), and any revert. Failures also go to the user. Do not ask about the merge method. Say what is happening, and why before a question.

**When nobody can answer** (an unattended run), questions become stops:
- Deploy setup missing → stop before the merge and report it.
- The merge needs an approval given in advance for this step, such as a policy entry. In the DevKit pipeline that is the value `approve-merge` for `ship:deploy` in `.claude/dk-policy.yml`; `run` or anything else is not an approval. It counts only when the readiness report has no blockers and no warnings; otherwise stop with the PR open.
- A failed deploy or an unhealthy site → stop and report the evidence with the exact revert commands from Step 8. An approval to merge is not an approval to revert.

## Step 0: Platform and setup

`<base>` is the branch the PR targets. **On GitLab or an unknown host,** follow [gitlab.md](references/gitlab.md) instead of the `gh` steps.

**In a cloud session** (`CLAUDE_CODE_REMOTE` is `true`), or where `gh pr` is refused, use the REST call for the same thing from `${CLAUDE_PLUGIN_ROOT}/references/github-rest.md` in Steps 1, 2 and 4. Every rule here stays: the readiness report, the approval, the head match, and no merge in an unattended run without `approve-merge` and a clean report.

If CLAUDE.md has no `## Deploy Configuration` section, run [setup.md](references/setup.md) first. If that section or the deploy workflows changed since the last successful run, confirm them again as it describes.

## Step 1: Find the PR

`gh auth status` must pass (over REST: the access call). Without a PR number: `gh pr view --json number,state,title,url,mergeStateStatus,mergeable,baseRefName,headRefName`. No PR → stop (run `ship` first). Merged → nothing to merge. Closed → it must be reopened. Say which PR you found.

## Step 2: Checks on the head

`gh pr checks --json name,state,bucket`:
- A required check failing → **STOP** and list them.
- Pending → `gh pr checks --watch --fail-fast`, for up to 15 minutes (run it in the background if your shell limit is shorter). Still pending → **STOP**.
- Passing → record the commit they ran on (`gh pr view --json headRefOid -q .headRefOid`) as `<head>`.

**Docs check.** The `## Documentation` section of the PR body names the commit its docs were checked at. If that commit is not `<head>`, run `git diff --name-only <commit> <head>`. Anything other than `.dk-state`, `docs/state/STATE.md` and `docs/state/journal/`: **STOP**, list the commits, and re-run `docs-update`. With no such line, count a warning in Step 3.

`gh pr view --json mergeable` showing CONFLICTING → **STOP**.

If the project tracks a VERSION file and another PR has landed, making this version stale or duplicate → **STOP** and go back to `ship`. Do not bump here.

## Step 3: Readiness report and yes

- **Records:** with the PR's branch checked out and `<head>` in its history, run `review-coverage.mjs <base>`. When `finalGate.status` is not `none`, each of these is a blocker: a status other than `passed` (`stale`, `BLOCKER`, `missing`, `invalid`), an entry in `uncovered`, `uncommitted` or `openFindings`. Go back to `/dk:final:gate` or `ship`.
- **Review**, when the status is `none`: compare the newest review evidence (review records, commits or PR approvals) with the head, ignoring commits that only change docs, comments, version or changelog. 0 commits since → CURRENT; 1-3 → RECENT; 4 or more, or a later fix, refactor or rewrite, or 5 or more files → STALE. STALE or NOT RUN is a warning: offer a quick review of the diff now, a full review first, or skip. If the quick review commits fixes, stop and run this step again from Step 2.
- **Tests:** run them now. A failure is a blocker. No recent result for existing E2E or eval suites is a warning.
- **PR body:** missing features, stale text or wrong version against `git log origin/<base>..HEAD` is a warning.
- **Docs:** a new feature with no CHANGELOG or VERSION change is a warning.

Show the report with blockers and warnings counted, and ask: merge, hold and fix, or merge anyway.

## Step 4: Merge

```bash
gh pr merge --auto --squash --delete-branch --match-head-commit <head>
```

Use the configured merge method in place of `--squash`. For `milestone/<M>` prefer `--merge` when the repository allows it, because the review records and the vault point to its commits. If auto-merge is not enabled, run it without `--auto`. Over REST there is no auto-merge: merge directly with `sha` set to `<head>` once every check has passed, and delete the branch afterwards under the same rule. Always keep `--match-head-commit`. If the head moved, go back to Step 2; the old approval does not cover the new head. When the head is `milestone/<M>`, leave out `--delete-branch`: it would also delete the local branch, which may hold unpushed commits.

After a non-zero exit, do not retry the merge. Read `gh pr view --json state,mergeCommit,mergedAt,autoMergeRequest`:
- `MERGED` → the merge happened; take the SHA and continue.
- `OPEN` with `autoMergeRequest` → queued.
- `OPEN` without it, or `CLOSED` → **STOP** and show the error and state.

**Queued:** poll the state every 30 seconds for up to 30 minutes. Back to `OPEN` without auto-merge → **STOP** (a check failed on the merge commit).

**Milestone branch:** once merged, continue on a close branch that carries the commits made after the last push:

```bash
git fetch origin <base>
git checkout -b milestone/<M>-close milestone/<M>
git rebase --onto origin/<base> <head>     # unknown <head>: git fetch origin pull/<number>/head first
```

Commit the deploy report and anything else after the merge there. `/dk:close:milestone`, the last step of the milestone, merges it and deletes both branches; until then `milestone/<M>` stays, for a fix after a revert.

If another worktree sits on `<base>` with no uncommitted work, offer to remove it (no `--force`, never the current or primary tree).

## Step 5: Deploy route

Use the Deploy Configuration (platform `none` skips to Step 9), then look for a run on the merge SHA: `gh run list --branch <base> --limit 5 --json databaseId,name,status,workflowName,headSha`.

- A URL given as an argument is the one to check.
- A docs-only change needs no deploy or check.
- No workflow and no URL → ask once for the production URL, or confirm there is nothing to verify.
- With a staging URL and a code change, offer staging first (Steps 6-7 on staging, then on production), production only, or staging only (verdict STAGING VERIFIED).

## Step 6: Wait for the deploy

Poll the workflow run or the configured status command every 30 seconds; for auto-deploy platforms wait about a minute, then poll the URL.

On failure, ask: read the logs, revert now, or continue to the health check. At the 20-minute timeout, ask whether to keep waiting; if the user skips, record Deploy: TIMEOUT — the outcome is unknown, so never report it as PASSED.

## Step 7: Check production

Scale to the diff: config only → HTTP 200; backend → status and error probes; frontend or mixed → 200, real content rather than an error page, and with a browser available, no critical console errors, load under 10 seconds and a screenshot. Say when there was no browser.

On a failure, show the evidence and ask: expected (warming up), revert, or investigate.

## Step 8: Revert

Only when the user chooses it.

```bash
git fetch origin <base> && git checkout <base> && git pull --ff-only origin <base>
git revert <merge-commit-sha> --no-edit        # add `-m 1` if it is a merge commit
git push origin <base>
```

Then return to your branch. On conflicts, give the user the SHA to revert by hand. On a protected base, open a revert PR instead. Never force push.

## Step 9: Report

```
LAND & DEPLOY REPORT
PR:           #<number> — <title>
Merged:       <timestamp> (<merge method>, <auto/direct/queue>)
Merge SHA:    <sha>
Timing:       CI wait <d> | queue <d> | deploy <d> | verify <d> | total <d>
Reviews:      <CURRENT / RECENT / STALE / NOT RUN>  Inline fixes: <n or no>
Tests:        <PASSED / BLOCKER>
CI:           <PASSED / SKIPPED>
Deploy:       <PASSED / FAILED / NO WORKFLOW / CI AUTO-DEPLOY / TIMEOUT>
Staging:      <VERIFIED / SKIPPED / N/A>
Verification: <HEALTHY / DEGRADED / SKIPPED / REVERTED>  (scope, console, load time)

VERDICT: <DEPLOYED AND VERIFIED / DEPLOYED (UNVERIFIED) / STAGING VERIFIED / REVERTED / MERGED (NOT DEPLOYED)>
```

`MERGED (NOT DEPLOYED)` is for a project with no platform, or nothing to deploy.

Save it to `docs/milestones/<M>/phases/<NN>-<slug>/reports/deploy/<date>-pr<number>.md` (per `${CLAUDE_PLUGIN_ROOT}/references/doc-sitemap.md`), taking the milestone from the branch name and its last phase; outside a milestone, from the PR body. Commit it, on `milestone/<M>-close` in the DevKit pipeline. If features shipped without doc updates, suggest `/docs-update`.
