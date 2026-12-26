---
name: systematic-debugging
description: Use when a bug, test failure, crash, slowdown or other unexpected behaviour needs its cause found and fixed. Covers reproducing, testing hypotheses with evidence, parallel investigation of competing causes, and proving the fix.
---

# Systematic debugging

The outcome is a cause you can demonstrate, one small fix at that cause, and a test that fails without the fix. If the error already names the line and the cause, confirm it, fix it and go straight to "Prove it".

This skill owns the method. The `debugger` agent adds session files, recall of past bugs, checkpoints and return formats.

## Find the cause

**Reproduce it before you change anything.** Get the failure on demand and cut it down to the smallest case. If you cannot reproduce it, collect more data (logs, inputs, versions, timing); do not guess at a fix.

**Find where it goes wrong, not where it shows.** Follow the bad value back through its callers until you reach the code that first made it wrong.
- It used to work: look at `git log` for the affected files, or use `git bisect`.
- Similar code works: compare the two and explain every difference.
- Several components are involved: record what enters and leaves each boundary, run once, and see which boundary breaks. Across services, follow one failing request by its ID and line up timestamps with deploys and config changes. The first error in the chain is the suspect; the later ones are usually its effects.
- A test leaves files or state behind: `scripts/find-polluter.sh <path> '<test glob>'` in this skill's folder names the test that does it.

**Test one hypothesis at a time.** State it as a claim that could be wrong: "the session is lost because the component remounts on route change", not "something is off with state". Before each test, say what you expect to see if the claim is true and what would disprove it. Change one thing per test, and undo it if the claim fails. Start with causes that are cheap to rule out, such as a wrong path, a stale cache or a missing variable. Prefer one fault that explains every symptom over several that must coincide.

A cause is confirmed when it explains all the symptoms and changing only that makes the failure disappear. Until then, call it a hypothesis, also in your report.

If you search the web, search for the kind of error. Remove hostnames, IP addresses, file paths, SQL and customer data first.

## When several causes compete

If two or more causes are plausible and nothing yet separates them, and you can start agents, send one investigator per cause, all in one message. Do not do this when one cause clearly leads.

- Each gets the same symptom, reproduction and evidence, and exactly one hypothesis to confirm or rule out, with proof: `file:line`, output, a measurement.
- "Ruled out: the pool never exceeded 4 of 20 connections during the failure" is a result. "Probably not this" is not.
- Investigators do not fix anything. Several agents editing at once leave changes that nobody can attribute. Any temporary logging is removed before they report.

| Result | Next |
|---|---|
| One confirmed | Fix it |
| Several confirmed | They are not independent, or the proof was weak. Find the evidence that separates them. Do not fix two things |
| None confirmed | Look for new causes with what was ruled out. This counts as one failed hypothesis |

If you cannot start agents, begin with the test that separates the most causes.

## Fix it

- Announce the narrowest directory that holds the cause, and edit only there: "Edits restricted to `src/auth/` for this debug session." If the bug really spans the repo, say so instead. The `dev-kit-core:guard` skill can enforce the limit.
- Write the regression test first and see it fail for this bug. `dev-kit-core:testing` covers what makes it a good one.
- Make the smallest change that removes the cause. Leave other improvements out and mention them in the report.
- If bad data can reach the same place by another route, add a check there too.
- If the fix needs more than 5 files, stop and ask: go ahead, split it, or rethink it.

## Prove it

- Run the original reproduction, the regression test and the full suite. Show the output.
- Explain why the fix works. If you cannot, the cause is not confirmed yet.
- For an intermittent failure, run it enough times that a pass means something.
- Remove temporary logging and debug code.
- If you could not run something, say which check is missing. Do not report the fix as verified.

## When to stop

After 3 failed hypotheses, or 3 fixes that did not hold, stop and ask the operator. When each fix uncovers a new problem somewhere else, the design is usually at fault, so say that.

```
3 hypotheses tested, none match. This may be a design problem, not a single bug.

A) Continue: I have a new hypothesis: [describe]
B) Bring in someone who knows this system
C) Add logging and wait for it to happen again
```

If the cause is outside this code, such as a provider or the network, show the evidence for that, handle the failure where it enters, and add logging that would catch it next time.

## Report

```
DEBUG REPORT
Symptom:         [what was observed]
Root cause:      [what was wrong, file:line]
Fix:             [what changed, file:line]
Evidence:        [output that shows it]
Regression test: [file:line]
Related:         [earlier bugs here, other places with the same fault, damage already done]
Status:          DONE | DONE_WITH_CONCERNS | BLOCKED
```

- DONE: cause confirmed, fix applied, regression test and full suite pass.
- DONE_WITH_CONCERNS: fixed, but something could not be verified. Say what.
- BLOCKED: the cause is still not confirmed. Say what was ruled out.
