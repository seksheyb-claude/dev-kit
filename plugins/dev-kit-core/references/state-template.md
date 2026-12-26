# STATE.md

`docs/state/STATE.md` says where the project is, for a session that starts cold. `/dk:run` is its only writer: it
overwrites the file at each session boundary and when a milestone closes. A project driven by hand has none. Keep
it under 50 lines; history goes in the journal, and a lasting decision in its own document.

```markdown
# Project State

Milestone: <M>
Phase: <NN> <name>, <next to start | in progress | done>, of <Y>
Updated: YYYY-MM-DD, after /dk:<command>

## Decisions
- {decision that no other document holds yet, and why}

## Open
- {question, blocker or concern that affects later work, and who has to settle it}
```

- `Milestone:` and `Phase:` are always there. Before the roadmap exists, the phase is `-`.
- Leave out an empty section. Remove an entry once another document holds it or it is settled.
- The phase's own decisions are in its `CONTEXT.md`; do not copy them here.
