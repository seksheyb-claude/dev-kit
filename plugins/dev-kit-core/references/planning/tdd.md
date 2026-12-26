# Test-first plans

Test-first helps when the expected results are clear before the code exists: a bug to reproduce, a
calculation, a parser, validation rules, a state machine. It helps little with layout, config or wiring.

- **One task**: `tdd="true"` on the `<task>` and a `<behavior>` block that lists input and expected
  result.
- **A whole plan**: `type: tdd` in frontmatter, for one feature with many cases. Its tasks use the same
  `<task>` block with `tdd="true"`.
- **`workflow.tdd_mode` on**: use it for every task with clear input and output rules.

The builder commits in this order:

1. `test(<NN>-<MM>): ...`, a test that fails because the behaviour is missing. A test that passes
   already means the behaviour exists or the test is wrong; find out which first.
2. `feat(<NN>-<MM>): ...` or `fix(...)`, the code that makes it pass.
3. `refactor(<NN>-<MM>): ...`, if there is something to clean up.

If a commit is missing or out of order, the builder says so in the SUMMARY.
