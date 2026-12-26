# Docs drift (weekly)

You are correcting documentation that recent code changes made wrong. This run starts with no history.

## Result
One pull request that makes the affected documentation true again. Never merge.

## Scope
What merged into the default branch in the last 7 days, and the documentation those changes affect:
READMEs, guides, API and configuration references, examples, and `CLAUDE.md`. Dated records such as
changelog history, decision records and milestone reports stay as written. Gaps that older changes
left are out of scope.

## Evidence
The week's commits and merged pull requests, and the current code. Check each claim you change against
the code, and run changed commands and examples where you can.

## Pull request
For each correction, name the code change that made the old text wrong. Where the code looks wrong and
the documentation right, leave the text and say so.

## Earlier runs
Look for an open pull request whose head branch starts with `claude/docs-drift-`. If there is one, add
to its branch instead of opening another. Otherwise branch as `claude/docs-drift-<date>`.

## Done
The pull request is open or updated. If the week's changes made nothing wrong, change nothing and say
so.
