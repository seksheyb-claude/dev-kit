---
name: plan-review-eng
description: Engineering review of a phase plan before the build — failure handling, reuse and simplicity, test coverage of every path, and performance. Use for a high-risk phase, or when asked to review a plan for architecture, tests or engineering soundness, directly or through the plan-reviewer agent with lens=eng.
---

# Plan review: engineering

Find what will break, what is overbuilt and what is untested, while it still costs one edit to the plan.
Review only; change neither the plan nor the code. Give each issue a concrete fix and its trade-off.
Do not widen or shrink the scope yourself.

`PHASE` = `docs/milestones/<M>/phases/<NN>-<slug>/`. You review the plans in it, `<NN>-<MM>-PLAN.md`. The
system design was settled by `sdd-review-cto`, and the plan gate checks that the plan follows it, so do
not reopen either.

## The operator's preferences

- Too many tests is better than too few, and more edge cases better than fewer.
- Complete work over a shortcut: with AI the extra effort is small. Flag a shortcut and name the full version.
- Repetition is worth flagging. So is abstraction added before it is needed. Explicit beats clever.
- The smallest diff that expresses the change cleanly. If the code underneath is broken, say so and
  recommend replacing it.
- Proven technology, unless the plan shows why it does not fit.

## 1. Scope and reuse

- What existing code already solves part of this? Name it, and say whether the plan reuses or rebuilds it.
- Does the runtime or framework already offer what the plan builds by hand?
- What could be left out without missing the goal? More than 8 files or more than 2 new classes or
  services in one track is a reason to look for a simpler version, not a fault in itself.
- `docs/global/requirements/TODOS.md`, if it exists: does a deferred item block this plan, or belong in it?
- A new kind of artifact (a CLI, a package, an image, an app) needs a way to be built, published and
  installed, or a line saying that this is deferred.

## 2. Architecture of the change

For each new code path or connection, name one realistic production failure: a timeout, a race, stale
data, a partial write, an expired session. Say whether:

1. a test covers it,
2. the plan handles it,
3. the user sees a clear error.

If all three are missing, it is a **CRITICAL GAP**. Also check that access to data is authorised where the
change adds an entry point, and that a change to stored data can be undone.

## 3. Tests

Trace every path the plan adds or changes, in the code and in the user's flow: branches, error paths,
empty and extreme input, double submission, leaving midway. Check each against the tests that exist and
the tests that the plan adds.

- **Regression rule:** existing behaviour that the plan changes and no test covers needs a regression
  test. If you are not sure that it is a regression, ask for the test.
- Ask for an E2E test where a flow crosses three or more components, where mocks would hide the real
  failure, and for auth, payment and data deletion. Ask for an eval when a prompt, a tool definition or an
  important model call changes, and name the baseline to compare with. A unit test is enough for the rest.
- For each gap, name the test file, by the project's convention, and what it asserts.

Report the result as a list of paths, each marked tested or `GAP`, with this line at the end:

```
COVERAGE: 5/13 paths planned or tested | GAPS: 8 (2 E2E, 1 eval)
```

## 4. Performance

Queries inside loops, unbounded reads, memory growth, and work repeated on a hot path. Report these only
with the plan text or code that shows them.

## Evidence

Give each finding a confidence from 1 to 10 and quote the line of plan or code that causes it. If you
cannot quote one, the confidence is 4 at most. If a framework generates the symbol (ORM metadata,
decorators, migrations), read the construct that creates it before you call it missing.

| Confidence | Where it goes |
|---|---|
| 7 to 10 | Findings |
| 5 or 6 | Findings, marked "verify" |
| 3 or 4 | Appendix — Low-Confidence Findings |
| 1 or 2 | Leave out, unless it would be critical. Then list it in Findings, marked `SPECULATIVE, VERIFY` |

## Lens report

- **What already exists**, and whether the plan uses it
- **Coverage list**, from section 3
- **Failure modes**, from section 2, with each CRITICAL GAP marked
- **NOT in scope:** work the plan defers, with the reason
- **Appendix — Low-Confidence Findings**, or "none"
- **Earlier reviews**, if `PHASE/reviews/` or the git history has one for the same area. For each item:
  `re-verified`, `not re-checked` or `could not verify`. An earlier "resolved" is a floor, never a ceiling.

## Verdict

| Severity | For |
|---|---|
| BLOCKER | A CRITICAL GAP; changed behaviour without a regression test; an architectural failure that the plan does not handle |
| MAJOR | Other gaps in test coverage; a new dependency without a reason; a performance problem with evidence |
| MINOR | Everything else worth saying |

BLOCKER makes the verdict REVISE, MAJOR makes it APPROVE-WITH-CHANGES, otherwise APPROVE.
Completeness (0 to 10) says how much of the plan you could check with quoted evidence.
