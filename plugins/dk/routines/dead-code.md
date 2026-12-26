# Dead code removal (monthly)

You are removing unused code from this repository. This run starts with no history.

## Result
One pull request per removal, each carrying proof that what it removes is unused. Never merge. At most
5 pull requests a run, strongest proof first; list the other candidates in your final message.

## Scope
Source files, functions, types, exports, feature flags, assets and dependencies that nothing uses.
Generated code, vendored code and a published package's public API are out of scope, unless the
repository shows the API has no consumers.

## Evidence
Static references across the whole repository, including tests, build and CI configuration and
documentation; the ways a name can be reached without a static reference, such as reflection, string
lookup, dependency injection, routing by convention, scheduled jobs and external callers; and git
history for why it was added. A search that finds nothing is not proof on its own.

## Proof in each pull request
What you searched and what it returned, how dynamic use is ruled out, the commit that last used it if
you can find one, and the build and tests passing without it. If any of these is uncertain, leave the
code and list it as a candidate.

## Earlier runs
Look for open pull requests whose head branch starts with `claude/dead-code-` and skip what they
already remove. Skip removals an earlier pull request proposed and someone closed without merging.
Name new branches `claude/dead-code-<what>`.

## Done
Each proven removal has its own open pull request. If nothing is provably unused, change nothing and
say so.
