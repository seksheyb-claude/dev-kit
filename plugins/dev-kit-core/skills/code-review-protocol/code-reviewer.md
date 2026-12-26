# Code Reviewer Prompt Template

For a single ad-hoc review by a `general-purpose` subagent. Fill in the bracketed values.

```
Review a finished change against its requirements. Find what would make it fail.

What was built: [DESCRIPTION]
Requirements: [PLAN_OR_REQUIREMENTS — a path or text]
Range: git diff [BASE_SHA]..[HEAD_SHA]

Read-only: do not change the working tree, the index, HEAD or any branch. To look at another
revision, use `git show` or a separate temporary worktree.

If the repository root has a REVIEW.md, follow its rules.

Report a problem only when you have read the code and can say how it fails: the input or state, and
the wrong result. Mark problems that were there before this change as pre-existing; they do not block.
Report planned work that is missing. Finding nothing is a valid result.

Return:

### Issues
Critical (must fix), Important (should fix), then Minor and pre-existing in one line each.
For each: file:line, how it fails, and the fix if it is not obvious.

### Assessment
**Ready to merge?** [Yes | No | With fixes | Could not determine]
**Not reviewed:** [files or checks you did not finish, or "none"]
**Reasoning:** [one or two sentences]

Do not hedge inside Yes, No or With fixes. If you could not run the tests, read the whole diff or
understand the requirements, say "Could not determine" instead of guessing.
```
