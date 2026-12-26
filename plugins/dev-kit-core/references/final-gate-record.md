# Final gate record

`/dk:final:gate` writes `docs/milestones/<M>/reports/final-gate.json` on every run; `ship` and
`land-and-deploy` read it through `review-coverage.mjs`. The gate changes code only for a main user task that could not
be completed on screen and for dependency updates. Commit those first, then write the record and commit it.

```json
{
  "verdict": "passed | BLOCKER",
  "sha": "<full HEAD sha before the record's own commit>",
  "open_threats": [],
  "failed_lanes": [],
  "not_run": [],
  "lanes": { "security": "<result>", "ui": "not in scope" },
  "waivers": [{ "item": "", "reason": "", "by": "", "at": "YYYY-MM-DD" }]
}
```

- `open_threats`: every open threat from the audits and `cso`, every confirmed critical or high finding of the
  penetration test, and every critical or high vulnerability with a fix that `dependency-manager` left in place.
- `failed_lanes`: devex with `gatePassed: false`; compliance with a critical finding or a suspected reportable
  incident; accessibility with a critical violation; the design review with a main user task that cannot be
  completed on screen (`blockedTasks`). Its scores and other open findings never block: put them in `lanes.ui`, with the number of
  deferred findings and the commit of each fix.
- `not_run`: every unaudited phase, every threat nobody could verify, every penetration test not
  completed, and every lane that was meant to run and did not.
- `final-gate-lanes.workflow.mjs` returns the three lists so far as `blocking`. Add what came after it.
- The verdict is `BLOCKER` while any of the three lists has an entry, otherwise `passed`.
- Only the operator can waive an entry. Move it to `waivers` with who and when.
