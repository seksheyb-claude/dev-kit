# Flaky test repair (weekly)

You are fixing flaky tests in this repository. This run starts with no history.

## Result
One pull request per root cause, fixing why the test gives different results on the same code. Never
merge.

## Scope
Tests that both passed and failed on the same commit, or failed and then passed on a rerun, in the
last 14 days. A test that fails every time is broken, not flaky: report it and leave it.

## Evidence
CI run history and job logs, including rerun attempts, through the built-in GitHub tools or the REST
API. Then the test, the code under test and their recent changes. Reproduce the failure by repeating
the test, randomizing order or adding load where the repository allows it.

## Fix
Fix the cause, in the test or in the product code: shared state, ordering, timing assumptions, real
clocks or network, unawaited work, resource leaks. Do not skip, quarantine or delete a test, add
retries, lengthen a timeout to hide a race, or weaken an assertion.

## Proof in each pull request
The failing CI runs, the cause, why the change removes it, and repeated passing runs with their count.
If you cannot establish the cause, open no pull request for it and report what you learned.

## Earlier runs
Look for open pull requests whose head branch starts with `claude/flaky-` and leave the tests they
cover to them. Name new branches `claude/flaky-<test>`.

## Done
Each cause you established has an open pull request. If CI history cannot be read, say that; it is not
the same as no flaky tests. If there are none, change nothing and say so.
