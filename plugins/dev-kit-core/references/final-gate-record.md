# Final gate record

`/dk:final:gate` writes `docs/milestones/<M>/reports/final-gate.json` on every run, and the ship skill
reads it. First commit what the gate itself changed, such as design fixes and dependency updates; then
write the record and commit it.

```json
{
  "verdict": "passed | BLOCKER",
  "sha": "<full HEAD sha before the record's own commit>",
  "open_threats": [],
  "not_run": [],
  "lanes": { "security": "<result>", "ui": "not in scope" },
  "waivers": [{ "item": "", "reason": "", "by": "", "at": "YYYY-MM-DD" }]
}
```

- `open_threats`: every open threat from the audits, `cso` and the penetration test.
- `not_run`: every unaudited phase, every threat nobody could verify, and every lane that was meant to
  run and did not.
- `final-gate-lanes.workflow.mjs` returns both lists so far as `blocking`. Add what came after it.
- The verdict is `BLOCKER` while either list has an entry, otherwise `passed`.
- Only the operator can waive an entry. Move it to `waivers` with who and when.
