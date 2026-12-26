---
description: Hand back the checks only a person can do and record the answers. human_needed is never a pass.
argument-hint: "[NN]"
gate: verdict
on: "the last verdict is human_needed, from verify:phase, verify:remediate or verify:e2e, and an open item has needed_before: next-phase or no such field; or the milestone's last phase is done and any of its phases has an item without an answer"
blocking: true
---
With <NN>, take that phase's open items marked `needed_before: next-phase`, and those without the field. Without <NN>,
take every item of the milestone that has no answer: merge those that look at the same thing, and order them so that
one sitting covers them. Give me each with what to do and what to expect. If the app could not be run, give me the
command and the error; once that is fixed, verify the phase again.
Write each answer into the item's `human_verification` entry in its phase's VERIFICATION.md: `result` (`passed` or
`failed`), `confirmed_by` (me, by name) and `confirmed_at`. Record only what I told you. An answer I give during
another step is recorded the same way, there and then. The verdict, and each report's `status`, is one of:
- `gaps_found` if I reported an item as failed: add it to that phase's `gaps` with a new `gap_id`. `/dk:verify:remediate` builds it.
- `human_needed` while an item has no answer.
- `passed` when every item passed.
Then do what `${CLAUDE_PLUGIN_ROOT}/RUNBOOK.md` § Closing a phase says for each phase you touched, and commit.
