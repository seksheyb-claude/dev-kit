---
description: Debug a failure to root cause, with a regression test — as needed, any time.
argument-hint: "<symptom>"
gate: verdict
on: "any step reported a failure"
---
`/dev-kit-core:debug <symptom>` — if the symptom has several genuinely competing root causes, fan
the hypotheses out in parallel per systematic-debugging rather than trying them in turn. The debugger cannot
ask me: on `CHECKPOINT REACHED`, show me its steps and start it again with my answer and the session file. If
nobody can answer, end with that verdict; the bug is not fixed. At close-out, save the **Lesson** it returned,
if any, with the vault-save skill. Commit the fix, its test and the debug record on the current branch.
