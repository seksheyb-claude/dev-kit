# Which tests a phase needs

The planner plans these tests and the verifier checks for them, so both use this page.

Each requirement, acceptance scenario and constitution MUST that the phase touches has an automated test that
fails when the behaviour breaks. Two kinds are easy to miss:

- **What a browser shows or does**, such as "fits 360 pixels" or "works with a keyboard alone": a test in a real
  browser. Markup checks do not prove it. Use the project's browser tool; with none, prefer a browser already on
  the machine, driven without a new package, to a dependency the operator has to approve.
- **A setting that a requirement rests on**, when its effect cannot be produced in a test, such as a power cut: a
  test that reads the setting where the app uses it, for example on its own database connection.

No test is needed for what only a person can judge (does it look right, is it clear), for what needs a device,
place or account the build does not have, or for a rule about how people work. These are `<human-check>` items. If
part of an item can be tested, test that part and leave only the rest to a person.
