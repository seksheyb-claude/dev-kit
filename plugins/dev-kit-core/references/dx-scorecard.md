# DX scorecard

How developer experience (DX) is scored, before the build by `plan-review-devex` and on the real product
by `devex-review`. Both use these names and limits, so that the second can be compared with the first.

## Dimensions

| Dimension | Judge |
|---|---|
| Getting Started | Steps and time from nothing to a first real result. Prerequisites that are not checked, sign-up, email or card demands before any value, and how a key is obtained |
| API/CLI/SDK | Names that can be guessed, one consistent grammar, defaults that work, a way to override them, no failure hidden in a success response |
| Error Messages | Each error gives the problem, the cause and the fix, with the value that caused it and a link where one helps. The most useful line is not buried |
| Documentation | Found in under 2 minutes; examples run as pasted, with real auth and error handling; the version matches the product |
| Upgrade Path | What breaks, warnings in advance, a migration note for every breaking change, a codemod where it pays |
| Dev Environment | Editor support and types, non-interactive use in CI, test helpers, platforms |
| Community | Where to ask and whether anyone answers, runnable examples beyond hello world, a contributing guide, clear pricing |
| DX Measurement | How the project learns where developers get stuck, and whether TTHW is tracked |
| Inner Loop / Workflow | Live audit only: build, test and feedback time for people working in this repo |

## Scores

| Score | Meaning |
|---|---|
| 9-10 | Among the best tools of its kind |
| 7-8 | Good, small gaps |
| 5-6 | Works, with friction |
| 3-4 | Developers complain |
| 1-2 | Developers give up |
| 0 | Not addressed |
| `N/A` | COULD NOT DETERMINE: no access and nothing to infer from. Never a 0 and never a guess |

Give the evidence for every score, and what a 10 would look like for this product. The overall score is the
average of the scored dimensions; name the ones left out.

**TTHW** (time to hello world):

| Tier | Time |
|---|---|
| Champion | under 2 min |
| Competitive | 2 to 5 min |
| Needs work | 5 to 10 min |
| Red flag | over 10 min |

## Severity and verdict

| Severity | For |
|---|---|
| BLOCKER | TTHW over 10 minutes; any dimension at 2 or lower; friction that ends a developer's first session |
| MAJOR | Any dimension below 6; an error path without problem, cause and fix |
| MINOR | Polish, and scores of 6 or 7 |

Any BLOCKER makes the verdict REVISE, otherwise any MAJOR makes it APPROVE-WITH-CHANGES, otherwise APPROVE.
An `N/A` has no severity, but it must stay visible in the report.
