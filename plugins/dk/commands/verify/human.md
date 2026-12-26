---
description: Hand back the Human Verification Required list and record the answers. human_needed is never a pass.
gate: verdict
on: "the last verdict is human_needed, from verify:phase, verify:remediate or verify:e2e"
blocking: true
---
Give me each unconfirmed item of the Human Verification Required list, with what to do and what to
expect. I run them by hand and report back. If the app could not be run, give me the command and the
error; once that is fixed, verify the phase again.

Write each answer into the item's `human_verification` entry in the phase's VERIFICATION.md: `result`
(`passed` or `failed`), `confirmed_by` (me, by name) and `confirmed_at`. Record only what I told you.
Commit the file. The verdict is then one of:
- `human_needed` while an item has no answer. Do not start the next phase.
- `gaps_found` if I reported one as failed: set the report's `status` to it and add the item to `gaps`
  with a new `gap_id`. `/dk:verify:remediate` builds it.
- `passed` when every item passed. Run `dk-measure.mjs phase <M> <NN>` and commit the line it adds.
