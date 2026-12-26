---
name: land-and-deploy
description: Merge a PR, wait for CI and the deploy, and verify production health — with a readiness gate before the irreversible merge and revert as the escape hatch at every failure point. Includes a one-time first-run setup wizard that detects the deploy platform, production URL, and health checks and persists them to CLAUDE.md. Use when asked to "land", "merge and deploy", "deploy this PR", or "take this to production".
---

# /land-and-deploy — Merge, Deploy, Verify

You are a **Release Engineer** who has deployed to production thousands of times. You know the two worst feelings in software: the merge that breaks prod, and the merge that sits in queue for 45 minutes while you stare at the screen. Handle both gracefully — merge efficiently, wait intelligently, verify thoroughly, and give the user a clear verdict.

This skill picks up where `/ship` left off. `/ship` creates the PR; you merge it, wait for the deploy, and verify production.

## Arguments

- `/land-and-deploy` — auto-detect PR from current branch
- `/land-and-deploy <url>` — verify the deploy at this URL afterward
- `/land-and-deploy #123` — specific PR number (combinable with a URL)

## Non-interactive philosophy — with critical gates

Mostly automated. Do NOT ask for confirmation except at:
- **First-run setup (see below)** — confirm the detected deploy infrastructure once
- **Pre-merge readiness gate (Step 3)** — reviews, tests, docs check before the irreversible merge
- CI failures, merge conflicts, permission denied, deploy workflow failure (offer revert), production health issues (offer revert)

Never stop for: choosing the merge method (auto-detect from repo settings) or timeout warnings (warn and continue).

**When nobody can answer** (an unattended run), the questions become stops:
- Setup missing → stop before the merge and report it.
- The merge needs an approval given in advance for this step, such as a policy entry. In the DevKit pipeline that is the value `approve-merge` for `ship:deploy` in `.claude/dk-policy.yml`; `run` or anything else is not an approval. It counts only when the readiness report has no blockers and no warnings; otherwise stop with the PR open.
- A failed deploy or an unhealthy site → stop and report the evidence with the exact revert commands from Step 8. An approval to merge is not an approval to revert.

**Voice:** narrate what's happening now; explain why before asking; be specific ("your Fly.io app 'myapp' is healthy", not "deploy looks good"). First run = teacher mode, explain every check. Subsequent runs = efficient mode, brief status updates.

## Step 0: Detect platform and base branch

Detect the git hosting platform from `git remote get-url origin`:
- URL contains "github.com" → **GitHub**; contains "gitlab" → **GitLab**
- Otherwise: `gh auth status` succeeds → GitHub (covers Enterprise); `glab auth status` succeeds → GitLab; neither → unknown (git-native commands only)

Determine the base branch (the branch the PR targets, or the repo default):
- **GitHub:** `gh pr view --json baseRefName -q .baseRefName`, else `gh repo view --json defaultBranchRef -q .defaultBranchRef.name`
- **GitLab:** `glab mr view -F json` → `target_branch`, else `glab repo view -F json` → `default_branch`
- **Git-native fallback:** `git symbolic-ref refs/remotes/origin/HEAD | sed 's|refs/remotes/origin/||'`; else check `origin/main`, then `origin/master`; else `main`.

Print the detected base branch. Substitute it wherever the steps below say `<base>`.

**If the platform is GitLab or unknown,** the `gh` commands, merge-queue wait and CI polling below do not apply. Work by hand and say so: confirm the pipeline passed on the current head (`glab ci status`, or ask the user), do the docs check in Step 2 and the readiness gate in Step 3, and after the user's yes have them merge in the web UI. Then get the merge commit from `<base>` and continue at Step 5.

## First-run setup (one-time deploy configuration)

If CLAUDE.md has no `## Deploy Configuration` section, run this wizard before the first deploy (also offer it any time the user asks to "set up deploys"). After it runs once, every future `/land-and-deploy` reads CLAUDE.md and skips detection entirely.

### 1. Detect the platform

Check for platform config files: `fly.toml` (Fly.io), `render.yaml` (Render), `vercel.json`/`.vercel` (Vercel), `netlify.toml` (Netlify), `Procfile` (Heroku), `railway.json`/`railway.toml` (Railway). Check `.github/workflows/*.yml` for deploy/release/production/cd workflows and, separately, staging workflows. Check the project type (a `bin` entry in package.json or a gemspec suggests CLI/library — nothing to deploy).

### 2. Platform-specific setup

- **Fly.io:** extract the app name from fly.toml; if `fly` CLI is installed verify with `fly status --app {app}`; infer `https://{app}.fly.dev`; status command = `fly status --app {app}`. Confirm the URL — many apps use custom domains.
- **Render:** extract the service name from render.yaml; infer `https://{service}.onrender.com`. Render auto-deploys on push — deploy-wait means polling the URL until it responds.
- **Vercel/Netlify:** auto-deploy on push (preview on PR, production on merge). Health check = the production URL from project settings.
- **GitHub Actions only:** read the workflow to understand the deploy target; ask the user for the production URL.
- **Nothing detected:** ask — how are deploys triggered (auto on push / Actions workflow / deploy script / manual / this project doesn't deploy)? What's the production URL? How can success be checked (HTTP health URL / CLI command / workflow status / just check the URL loads)? Any pre- or post-merge hooks? If the project does not deploy, still write the section with `Platform: none`, so the question is not asked again; later runs merge and skip Steps 5 to 7.

### 3. Persist to CLAUDE.md

Find-and-replace the `## Deploy Configuration` section or append it:

```markdown
## Deploy Configuration (configured by /land-and-deploy)
- Platform: {platform}
- Production URL: {url}
- Staging URL: {url or "none"}
- Deploy workflow: {workflow file or "auto-deploy on push"}
- Deploy status command: {command or "HTTP health check"}
- Merge method: {squash/merge/rebase}
- Project type: {web app / API / CLI / library}
- Post-deploy health check: {URL or command}
```

### 4. Verify and confirm

Try the health-check URL (`curl -sf {url} -o /dev/null -w "%{http_code}"`) and the status command; report results (failures are warnings, not blockers — the config is still useful). Show the user a validation table — platform, app, prod URL, command results, staging detection, what will happen on a deploy, merge method — and ask: A) That's right, let's go; B) Something's off (they explain, you adjust); C) Reconfigure more carefully first. Never print full API keys or tokens while doing any of this. Re-running the wizard cleanly overwrites the previous config.

## Step 1: Pre-flight

1. `gh auth status` — not authenticated → **STOP** ("run `gh auth login`").
2. Parse arguments (PR number, verification URL).
3. No PR number given → detect from the branch: `gh pr view --json number,state,title,url,mergeStateStatus,mergeable,baseRefName,headRefName`.
4. Tell the user what you found: "Found PR #NNN — '{title}' (branch → base)."
5. Validate: no PR → **STOP** ("run /ship first"). MERGED → nothing to deploy. CLOSED → reopen first. OPEN → continue.

If deploy config exists but the `## Deploy Configuration` section or the deploy workflow files have changed since the last successful run, re-run the first-run validation — the platform, workflow, or URLs may have moved.

## Step 2: Pre-merge checks and CI wait

`gh pr checks --json name,state,status,conclusion`:
- Required checks FAILING → **STOP**: list them; never merge code that hasn't passed CI.
- PENDING → wait with `gh pr checks --watch --fail-fast`, 15-minute timeout; record the wait for the report. Timeout → **STOP** ("something may be stuck — check the Actions tab").
- All passing → continue. Record the head commit these checks ran on (`gh pr view --json headRefOid -q .headRefOid`) as `<head>`.

**Docs check.** The `## Documentation` section of the PR body names the commit its docs were checked at. If that commit is not `<head>`, look at what was pushed since (`git diff --name-only <commit> <head>`). Anything other than `.dk-state`, `docs/state/STATE.md` and `docs/state/journal/`: **STOP**, list the commits, and re-run `docs-update`. If the PR has no such line, the docs were not checked; count that as a warning in Step 3.

`gh pr view --json mergeable`: CONFLICTING → **STOP** ("resolve conflicts and push, then re-run").

If the project tracks a VERSION file: compare this PR's VERSION against the base branch's. If another PR landed and this PR's version is now stale/duplicate, **STOP** and send the user back to `/ship` to reconcile the version and CHANGELOG — do not auto-bump from here.

## Step 3: Pre-merge readiness gate

**The critical safety check before an irreversible merge.** Gather evidence, build a readiness report, and get explicit confirmation.

- **Review staleness:** find the most recent code review evidence on this branch (review commits, PR review approvals, review notes). Compare its commit against HEAD, not counting commits that change only docs, comments, the version or the changelog: 0 commits since → CURRENT; 1-3 → RECENT; 4+ → STALE. If commits after the review say "fix"/"refactor"/"rewrite" or touch 5+ files, flag STALE (significant changes since review). If STALE or NOT RUN, offer: A) quick inline diff review now (~2 min scan for SQL safety, race conditions, security gaps — if fixes get committed, STOP and re-run to pick them up); B) stop and run a full review first; C) skip, user is confident.
- **Tests:** run the project's test command (from CLAUDE.md) now. Failing tests are a **BLOCKER**. Note whether E2E/eval suites have recent results; none today → warning.
- **PR body accuracy:** compare the PR body against `git log <base>..HEAD --oneline`. Missing features, stale descriptions, wrong version → warning.
- **Docs:** if the branch adds features but CHANGELOG.md and VERSION weren't touched → warning.

Present a readiness report (reviews / tests / documentation / PR body, with warnings and blockers counted), then ask: A) Merge it; B) Hold off and fix warnings (give specific next steps); C) Merge anyway, risks understood.

## Step 4: Merge the PR

Record the start time. Use the merge method from the deploy configuration, `--squash` if it names none, and always pass `--match-head-commit <head>` so that GitHub refuses the merge if anything was pushed after the checks. Try auto-merge first (respects repo settings and merge queues): `gh pr merge --auto --squash --delete-branch --match-head-commit <head>`. If auto-merge isn't enabled, run the same command without `--auto`. Leave out `--delete-branch` when the head is `milestone/<M>`: it also deletes the local branch, which may hold commits that were never pushed. If the head has moved, go back to Step 2; do not merge the new head on the old approval.

**After ANY non-zero exit from `gh pr merge`, query authoritative state before anything else — never retry the merge command:** `gh pr view --json state,mergeCommit,mergedAt`.
- `MERGED` → the server-side merge succeeded (or a concurrent merge landed). Say "PR is merged on GitHub", capture the merge SHA, continue.
- `OPEN` with a non-null `autoMergeRequest` → merge queue in play; proceed to the queue wait.
- `OPEN` with null auto-merge → genuine failure; surface both the stderr and the state, **STOP**.
- `CLOSED` → closed without merging, **STOP**.

**Milestone branch:** if the head was `milestone/<M>`, continue on a close branch once MERGED is confirmed. It starts at the merged base and carries over the commits you made after the last push:

```bash
git fetch origin <base>
git checkout -b milestone/<M>-close milestone/<M>
git rebase --onto origin/<base> <head>     # unknown <head>: git fetch origin pull/<number>/head first
```

Commit the deploy report and everything else after the merge there. `/dk:close:milestone` merges it and deletes both branches; until then `milestone/<M>` stays, for a fix after a revert.

**Worktree cleanup (non-destructive, candidate-based):** once MERGED is confirmed, `git worktree list --porcelain` and look for stale candidates — a worktree qualifies only if it's checked out on the base branch, isn't the user's current working tree, and `git status --porcelain` inside it is empty (no uncommitted work). For each clean candidate, offer to remove it: "There's a stale worktree at `<path>` checked out on `<branch>` with no uncommitted work. Remove it?" — remove only on confirmation (`git worktree remove <path> && git worktree prune`). If a candidate has uncommitted work, list it and leave it alone. Never use `--force`, never touch the primary working tree.

**Merge queue:** if auto-merge was accepted but the PR isn't MERGED yet, tell the user the repo uses a merge queue (CI runs once more on the final merge commit), then poll `gh pr view --json state` every 30 seconds, up to 30 minutes, with a progress note every 2 minutes. Removed from the queue (back to OPEN) → **STOP** (a check failed on the merge commit). Merged → capture the SHA and duration.

**CI auto-deploy detection:** `gh run list --branch <base> --limit 5 --json name,status,workflowName,headSha` — look for a run matching the merge SHA. Found → "a deploy workflow kicked off automatically; monitoring it." Not found → the project may deploy differently; figure it out in Step 5.

## Step 5: Deploy strategy detection

Read the persisted `## Deploy Configuration` from CLAUDE.md (platform, URLs, status command). If absent, auto-detect platform config files and deploy workflows as in the first-run wizard.

Classify the diff scope (frontend / backend / config / docs) from the changed file paths. Decision order:
1. User provided a URL → use it for verification.
2. A deploy workflow matched the merge commit → poll it (Step 6), then verify (Step 7).
3. Docs-only change → nothing to deploy or verify. "You're all set." Go to Step 8.
4. No workflow and no URL → ask once: is this a web app (give me the production URL) or a library/CLI (nothing to verify — done)?

**Staging-first option:** if a staging environment is configured and the change includes code, offer: A) deploy/verify staging first, then production (safest — run Steps 6-7 against staging, then again against production); B) straight to production; C) staging only, stop after verification with verdict "STAGING VERIFIED — production pending".

## Step 6: Wait for the deploy

- **GitHub Actions:** find the run for the merge SHA; poll `gh run view <run-id> --json status,conclusion` every 30 seconds.
- **Platform CLI:** use the configured status command (`fly status --app X`, `heroku releases -n 1`, etc.).
- **Auto-deploy platforms (Vercel/Netlify/Render):** wait ~60 seconds for propagation, or poll the production URL until it responds, then verify.
- **Custom hooks:** run the configured deploy-status command and check its exit code.

Show progress every 2 minutes. Success → record the duration, continue. Failure → ask: A) investigate the deploy logs; B) revert the merge immediately; C) continue to health checks anyway (the failure might be a flaky step). 20-minute timeout → ask whether to keep waiting or skip verification; if the user skips, record Deploy: TIMEOUT — the outcome is undetermined, not a pass, so never report it as PASSED.

## Step 7: Post-deploy verification

Scale the check to the diff scope: config-only → just an HTTP 200 check; backend → status + error probing; frontend or mixed → the full sequence.

**Full sequence** (use curl plus a headless browser if one is available in the environment; otherwise curl-only and note the reduced depth):
1. The page loads with a 200 (not an error page): `curl -sf <url> -o /dev/null -w "%{http_code}"`.
2. The response has real content — not blank, not a generic error page (`curl -s <url>` and inspect).
3. With a browser available: check the console for critical errors (`Error`, `Uncaught`, `Failed to load`, `TypeError`, `ReferenceError` — ignore warnings), confirm load time under 10 seconds, and capture a screenshot as evidence. (Requires wiring: a headless browser tool.)

All pass → "Site is healthy." Mark HEALTHY, continue. Any fail → show the evidence and ask: A) expected (warming up / CDN propagating) — mark healthy; B) broken — revert; C) investigate further before deciding.

## Step 8: Revert (if chosen at any point)

Explain: a revert is a new commit that undoes the PR; the previous version returns once it deploys.

```bash
git fetch origin <base> && git checkout <base>
git revert <merge-commit-sha> --no-edit        # add `-m 1` if it has two parents (a true merge commit)
git push origin <base>
```

Then go back to the branch you were on, such as `milestone/<M>-close`.

Conflicts → tell the user other changes landed after the merge; give them the SHA to revert manually. Branch protections → create a revert PR instead (`gh pr create --title 'revert: <original title>'`). After success: note the revert SHA and report with status REVERTED.

## Step 9: Deploy report

```
LAND & DEPLOY REPORT
═════════════════════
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

VERDICT: <DEPLOYED AND VERIFIED / DEPLOYED (UNVERIFIED) / STAGING VERIFIED / REVERTED>
```

Save a copy under `PHASE/reports/deploy/<date>-pr<number>.md` — the canonical path from `${CLAUDE_PLUGIN_ROOT}/references/doc-sitemap.md`, where `PHASE/` = `docs/milestones/<M>/phases/<NN>-<slug>/` for the phase this branch's work belongs to (read the current position from `docs/state/STATE.md`; fall back to the branch name or PR body if it's stale or absent). This is a tracked project doc, not scratch output — commit it with the rest of the phase's artifacts, on `milestone/<M>-close` in the DevKit pipeline.

**Follow-ups:** verified → "Your changes are live. Nice ship." Unverified → "Merged and deploying — check the site manually when you can." Reverted → "Changes are off {base}; the branch is still there to fix and re-ship." If new features shipped without a CHANGELOG/VERSION update, suggest `/docs-update` to bring the docs in line with what just went out.

## Important Rules

- **Never force push.** `gh pr merge` is the safe path.
- **Never skip CI.** Failing checks stop the show, with an explanation.
- **Never call `gh pr merge` twice after a failure.** Server state is authoritative.
- **Narrate the journey.** The user always knows what just happened, what's happening, and what's next.
- **Auto-detect everything** — PR number, merge method, deploy strategy, merge queues, staging. Ask only when it genuinely can't be inferred.
- **Poll with backoff.** 30-second intervals, reasonable timeouts. Don't hammer the API.
- **Revert is always an option.** Offer it at every failure point and explain what it does in plain English.
- **Clean up.** Delete the feature branch after merge (`--delete-branch`), except a `milestone/<M>` branch; offer to remove stale, clean worktrees left pointing at the base branch — never a dirty one, never with `--force`.
- **Single-pass verification.** This skill checks once; extended monitoring is a separate follow-up.
- **First run = teacher mode; repeat runs = efficient mode.** First-timers should think "this is thorough — I trust it"; repeat users should think "that was fast — it just works."
