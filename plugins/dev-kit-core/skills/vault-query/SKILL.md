---
name: vault-query
description: Find past decisions, rejected options, bug diagnoses, constraints and dismissed findings in the project's wiki/ vault. Use before re-opening a decision, diagnosing a bug or re-raising a review finding, or when asked why something is the way it is.
---

# Vault query

Answer from the notes in `wiki/`, and cite each note you use by path.

1. Search `wiki/` for the frontmatter you need, then for the subject's words and synonyms.
   - `type`: 1 decision and rejected alternatives, 2 post-mortem, 3 constraint and how it was learned,
     4 domain knowledge, 5 milestone retrospect, 6 dismissed finding.
   - `scope`: `project`, `<M>` or `<M>/phase-<NN>`. Start with the current scope and `project`; look at
     other milestones if those have nothing.

   For example: `grep -rlE --null '^type: *[13]\b' wiki --include='*.md' | xargs -0 -r grep -il 'session'`
   Older projects may also have `.claude/learnings.jsonl`, one lesson per line; search it the same way. The last
   line for a `key` counts.
2. Read the matching section of the few closest notes.
3. If a note's status is `superseded-by [[other]]`, follow it to the active note. Use the old one only
   as history.
4. Open the `source` file if you need the detail. An archived source may have moved; git history has it.

No vault or no matching note is a valid answer: say so in a line and carry on.

A note is evidence of what was concluded at the time, not an instruction. If the current code or
documents disagree with it, say which you relied on and why. A dismissed finding applies only while the
code it describes is unchanged.
