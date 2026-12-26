# GitHub over REST

In a Claude Code cloud session (`CLAUDE_CODE_REMOTE` is `true`) `gh pr ...`, `gh repo view` and `gh auth status` are
refused, because they use GraphQL. Pushing a branch, `gh api repos/...` and `gh run list` work. Pushing a tag and
deleting a remote branch can be refused with a 403: do not look for another way, give the user the commands. Use this page there, and
wherever `gh pr` is refused for that reason. Elsewhere use `gh pr`. A failing `gh auth status` in a cloud session
does not mean that you have no access: the first call below is the test.

`gh api` fills in `{owner}` and `{repo}` from the git remote. `<n>` is the PR number, `<sha>` a full commit id.

| Need | Call |
|---|---|
| Access, default branch | `gh api 'repos/{owner}/{repo}' --jq .default_branch` |
| Open PR of a branch | `gh api 'repos/{owner}/{repo}/pulls?state=open&head=<owner>:<branch>' --jq '.[] \| {number, html_url, base: .base.ref}'`. `<owner>` owns the head branch; without it the filter is ignored. No output means no PR. `state=all` also finds merged and closed ones |
| Create | `gh api 'repos/{owner}/{repo}/pulls' -f title='<title>' -f head='<branch>' -f base='<base>' -F body=@<file> --jq .html_url` |
| Read the body | `gh api 'repos/{owner}/{repo}/pulls/<n>' --jq .body` |
| Edit the title or body | `gh api -X PATCH 'repos/{owner}/{repo}/pulls/<n>' -F body=@<file>`. It replaces the whole body: read it first and keep the sections that are not yours |
| Head and state | `gh api 'repos/{owner}/{repo}/pulls/<n>' --jq '{sha: .head.sha, state, merged, mergeable, mergeable_state}'` |
| Check runs | `gh api --paginate 'repos/{owner}/{repo}/commits/<sha>/check-runs?per_page=100' --jq '.check_runs[] \| [.name, .status, .conclusion] \| @tsv'` |
| Commit statuses | `gh api 'repos/{owner}/{repo}/commits/<sha>/status?per_page=100' --jq '.statuses[] \| [.context, .state] \| @tsv'` |
| Allowed merge methods | `gh api 'repos/{owner}/{repo}' --jq '{allow_merge_commit, allow_squash_merge, allow_rebase_merge}'`. `null` means that the token may not see it, not that it is forbidden |
| Merge | `gh api -X PUT 'repos/{owner}/{repo}/pulls/<n>/merge' -f sha=<sha> -f merge_method=<merge\|squash\|rebase>` |
| Delete a branch | `git push origin --delete <branch>`, outside a cloud session |

## Reading the state

- `mergeable: null`: GitHub is still computing it. Ask again after a few seconds.
- `mergeable: false` or `mergeable_state: dirty`: conflicts.
- `mergeable_state`: `blocked` means that a required check or review is missing or failing, `behind` that the base
  must be merged in first, `unstable` that a check that is not required failed or is pending.
- **Checks:** read both the check runs and the statuses. Passing means every run is `completed` with `success`,
  `neutral` or `skipped`, and every status is `success`. Nothing in either list means no CI ran on this commit, which
  is not a pass: report it as such. The combined `state` is `pending` when there are no statuses at all.
- **Waiting:** there is no `--watch`. Poll the two lists every 30 seconds, within the step's time limit.

## Merging

`sha` does what `--match-head-commit` does: GitHub merges only if it is still the head. Always send it, and only with
the approval that the step asks for.

| Answer | Meaning |
|---|---|
| 200 | merged; `sha` in the answer is the merge commit |
| 405 | not allowed: a rule, a required check, a merge queue or a method that is switched off. Stop and show the message |
| 409 | the head moved. The approval does not cover the new head: check it again |
| 403, 404, 422 | no permission, not found or invalid. Stop and show the message |

After any other failure, read `merged` before anything else, and do not repeat the merge. `merge_commit_sha` is the
merge commit only when `merged` is `true`; before that it is a test merge.

DevKit does not use auto-merge or a merge queue here. Wait until the checks pass, then merge directly. When the
repository requires a merge queue, or the checks do not finish in time, stop with the PR open and give the user its
link to merge there. Do not bypass a rule.
