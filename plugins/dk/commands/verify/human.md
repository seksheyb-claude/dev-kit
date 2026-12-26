---
description: Hand back the Human Verification Required list. human_needed is never a pass.
gate: verdict
on: "verify:phase's goal verification returned human_needed"
blocking: true
---
Give me the Human Verification Required list, with what to do and what to expect for each item. I will
run the items by hand and report back. Do not mark the phase verified or start the next phase until I
have confirmed each one. If the app could not be run, give me the command and the error; once that is
fixed, verify the phase again. An item I report as failed is a gap: add it to the report with a new `gap_id`
and build it through `/dk:verify:remediate`.
