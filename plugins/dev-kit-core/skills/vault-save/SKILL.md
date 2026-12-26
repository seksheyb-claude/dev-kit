---
name: vault-save
description: Save the reasoning behind an artifact as a short note in the project's wiki/ vault. Use when a dk hook lists artifacts without a vault note, or when a decision, lesson, pitfall, bug diagnosis, constraint, research result, retrospective or dismissed review finding should outlast the session.
---

# Vault save

Write one note per artifact, holding what the artifact does not say: the options that lost and why,
the diagnosis behind a fix, the incident behind a constraint. Work unattended and ask nothing. If
`.dk-state` has `wiki: off`, stop.

A lesson that belongs to no artifact gets a note too, if it would save time in a later session: type 3 for a pitfall
or a quirk of the environment, type 1 for a choice. Its `source` is the code or config file it is about. A rule
that must hold on every turn, or a preference of the user, belongs in `CLAUDE.md` instead.

1. Run `dk-vault.mjs init`. It creates `wiki/` if the project has none.
2. Search `wiki/` for the artifact's path and its subject. If a note already covers the same decision,
   bug or claim, update it and add the artifact to its `source`. Otherwise create
   `wiki/<short-subject>.md`.
3. Write the note in this form:

   ```markdown
   ---
   type: 1
   scope: v2/phase-03
   status: active
   source: docs/milestones/v2/phases/03-auth/reviews/REVIEW.md
   ---

   # The conclusion, as a sentence

   The reasoning, usually 60-200 words.
   ```

   - `type`: 1 decision and rejected alternatives, 2 post-mortem, 3 constraint and how it was
     learned, 4 domain knowledge, 5 milestone retrospect, 6 dismissed finding (file, claim, reason).
   - `scope`: from the artifact's path: `v2/phase-03` under a phase, `v2` elsewhere under a
     milestone, otherwise `project`.
   - `source`: the path from the project root, or a list of paths. It is the link to the artifact, so
     do not copy the artifact's content.
   - Link related notes with `[[note-name]]`.
4. If the decision replaces an earlier one, write the new note first, then set the old note's status
   to `superseded-by [[new-note]]` and leave the rest of it as it was.
5. Run `dk-vault.mjs saved <each note>` and fix what it reports until it exits 0. This also clears the
   artifacts from the save queue. If a later edit added no new reasoning, run it on the existing note
   without changing the note.

If an artifact holds no reasoning worth keeping, write no note: run `dk-vault.mjs skip <artifact>...`
and say which ones you skipped and why.

Write only reasoning found in this conversation or the artifact. Where it is no longer known, say so in
the note. Leave out secrets, credentials and personal data.
