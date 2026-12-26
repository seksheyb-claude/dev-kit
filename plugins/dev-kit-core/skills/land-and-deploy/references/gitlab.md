# GitLab and unknown hosts

The `gh` checks, merge and merge-queue steps do not apply. Work by hand and say so.

1. Confirm that the pipeline passed on the current head (`glab ci status`, or ask the user). A failed or pending pipeline stops the step.
2. Do the docs check (Step 2) and the readiness report (Step 3).
3. After the user's yes, have them merge in the web UI. Do not merge for them.
4. Get the merge commit from `<base>` and continue at Step 5. For a `milestone/<M>` head, make the close branch as in Step 4; the head branch stays.
