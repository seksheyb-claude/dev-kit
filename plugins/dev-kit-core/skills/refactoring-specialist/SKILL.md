---
name: refactoring-specialist
description: Use when refactoring, reducing complexity or duplication, restructuring legacy or untested code, or extracting, renaming or simplifying existing structure. Keeps behaviour exactly the same and proves it with tests at every step.
---

# Refactoring

The outcome is a better structure with the same behaviour, shown by the same tests passing before and after. A change
in behaviour is a feature or a bug fix, and goes in its own commit.

## Rules

1. **Tests first.** Do not refactor code that no test covers. Write characterization tests that record what it does
   today, its bugs included. Report those bugs; do not fix them here.
2. **One refactoring at a time**, then run the tests. If they fail, undo the step instead of repairing forward.
3. **One commit per step**, named after the refactoring: "Extract validateOrder from processOrder". Every commit
   passes the tests.
4. **Use a tool for changes across files**, such as a language-server rename or a codemod. Then search for what it
   cannot see: strings, reflection, config, templates and documentation.
5. **Stay in scope.** List other problems you notice; do not fix them.
6. **Keep the public API.** If the task includes a breaking change, deprecate or version it, and add contract tests
   first.

For one mechanical change across many files, use `sprint-execution`, "Large mechanical changes".

## Special cases

- **No tests and hard to test:** find a place where you can observe or replace behaviour without editing the logic.
  Make the smallest change that gets the code under test, then follow the rules above.
- **Speed matters:** measure before and after.
- **Database:** make each schema change its own step that can be reviewed and reversed, apart from the code change.

## Report

What changed and why, the test command and its result before and after, and measured changes in complexity or
duplication if a tool gave them. Then the bugs and problems you left alone.
