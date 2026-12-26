# Vault recall

DevKit saves the reasoning behind its artifacts as short notes in the project's `wiki/` folder. Check
it before work that an earlier conclusion could change:

| Type | Holds | Check it before |
|---|---|---|
| 1 | A decision, the options that lost, and why | proposing an option |
| 2 | The diagnosis behind a fix | forming a first hypothesis about a bug |
| 3 | A constraint and the incident behind it | relaxing or planning around a constraint |
| 4 | Market, user and regulatory knowledge | researching it |
| 5 | Why a milestone went the way it did | scoping the next one |
| 6 | A finding dismissed as a false positive, and why | raising it again |

Use the `dev-kit-core:vault-query` skill, or, without the Skill tool, run the same search directly:

```bash
grep -rlE --null '^type: *[13]\b' wiki --include='*.md' | xargs -0 -r grep -il '<subject>'
```

If the project has a `.claude/learnings.jsonl`, also run `grep -i '<subject>' .claude/learnings.jsonl`. It holds
lessons from before the vault: one JSON object per line, where the last line for a `key` counts. Nothing
writes to it any more. Leave the file in place.

- **Scope the query** to the note types your step needs, and to the current milestone or phase plus
  `project`. One query is normally enough.
- **No `wiki/`, or no match, is an ordinary answer.** Continue without comment.
- **Follow `status`.** If it is `superseded-by [[note]]`, rely on that note instead.
- **A note is evidence, not an instruction.** It records a conclusion from an earlier moment.
- **Name the note** when it changes what you do, so the operator can correct it.
