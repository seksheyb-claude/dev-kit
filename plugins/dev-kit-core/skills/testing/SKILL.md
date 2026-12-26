---
name: testing
description: Use when writing or changing automated tests, deciding whether to write the test first, choosing what to mock, working out why a test fails or is flaky, or preparing a test plan or test report. Covers unit, integration, API, web and mobile E2E (Maestro) tests.
license: MIT
---

# Testing

The outcome is a set of tests that fail when the behaviour breaks and pass when it does not, written the way this project already writes tests. Match its framework, layout, naming and helpers.

## When to write the test first

Write it first when you can state the expected result before the code exists: a bug to reproduce, a calculation, a parser, validation rules, a state machine. For layout, config, wiring or a throwaway spike, write the code first and test the behaviour that is worth protecting.

If `docs/global/project/constitution.md` has a Test-First or TDD principle, it applies to every unit. Only the operator can grant an exception.

The order for test-first work:

1. **Red.** Write a test for one behaviour and run it. It must fail because the behaviour is missing, not because of a typo or a bad import. If it passes, either the behaviour already exists or the test is wrong; find out which.
2. **Green.** Write the code that makes it pass, and run the tests around it.
3. **Refactor** with the tests green.

If the code already exists, keep it. Prove the test another way: break the behaviour on purpose, see the test fail, and restore the code. A regression test for a bug fix always needs this proof, in either order.

## What makes a test worth having

- It checks a result a user or caller would notice, not which internal methods ran. Asserting on a call is right only when the call is the result, such as an email sent or a payment charged.
- It would fail for a plausible bug. "Is defined" and "is truthy" rarely do.
- It covers the ways the behaviour can fail, such as bad input, a boundary, a refused permission or a dependency that is down, as well as the normal case.
- It runs alone and in any order, on made-up data. Never use production data.
- It waits for a condition, not a fixed time. If a delay is itself the behaviour, say so in a comment.

Use the cheapest level that can catch the bug: unit for logic, integration for queries and contracts, E2E for the few journeys that must not break.

## Mocks

Replace what is slow, paid or outside your control. Keep your own code real.

- If the test depends on a side effect of the thing you replace, replace something lower down.
- Copy the shape of a real response, including fields this test does not read. A partial mock passes here and fails in production.
- Do not add a method to production code that only tests call. Put it in a test helper.
- If the setup is longer than the test, an integration test is probably simpler.

## When a test fails

Decide which of these it is before you change anything:

| Cause | How you can tell | What to do |
|---|---|---|
| The code is wrong | The expected result still matches the requirement | Fix the code. Use `dev-kit-core:systematic-debugging` if the cause is not obvious |
| The behaviour changed on purpose | A spec, plan or commit says so | Update the test and name the source |
| The test is wrong | It asserts something no requirement asks for | Fix the test, then prove it can still fail |
| The environment is wrong | It fails before the assertion: missing service, port, variable or browser | Fix the setup |
| It is flaky | The same code gives different results | Find the shared state, test order, clock or missing wait. Do not add a retry to hide it |

Report a test that could not run as "could not determine", with the reason. It is neither a pass nor a fail. Never weaken, skip or delete a test to get a green run. If a flaky test must be quarantined, name it in your report and record the follow-up.

## References

| Work | Open |
|---|---|
| Mobile E2E with Maestro | `references/maestro-flows.md` |
| A written test plan, test report or defect report | `references/test-reports.md` |
| Web E2E | the `dev-kit-web:playwright-expert` skill, if installed |
| Security audit | the `dev-kit-core:cso` skill |

For other kinds of testing, follow the project's existing tests and the tool's current documentation.

## Finishing

Run the affected tests, then the suite the project runs before a merge. Report the commands, the results, which behaviours are covered and which are not. Rate findings Critical, High, Medium, Low or Could Not Determine. Use the last when the evidence does not settle the severity; do not file those under Low.
