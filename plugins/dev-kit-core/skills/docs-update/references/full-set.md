# Full documentation set

For a feature, module or project that has little or no documentation. Agree on three things first: the
scope, where the pages go (existing files, a `docs/` folder, or a summary in the README with detail in
`docs/`, which we recommend), and the format, taken from any docs site already in use.

## Research

Read before you write:
1. The planning documents, if the project has them. They state intent better than code does: the
   `spec.md` and its `US-xxx` stories, `docs/global/architecture/SDD.md`, the ADRs, and the phase plan.
2. The entry points, the manifest and the configuration.
3. For each thing you will document: the full implementation, its tests, which show edge cases and real
   usage, and what calls it.

## Plan the pages

Each page serves one kind of reader. Do not mix them; link between them.

| Kind | The reader wants | Must have |
|---|---|---|
| Reference | exact facts | every public item with type, default and limits, taken from the code; examples that run |
| How-to | to finish a task | title starting "How to", prerequisites, exact steps, how to confirm it worked, common failures |
| Tutorial | to learn by building | something working by step 3, every command shown, visible output at each step |
| Explanation | to know why | the problem, the approach, the trade-offs, the alternatives and why they lost |

| Thing | Usual pages |
|---|---|
| User-facing feature | reference, how-to, tutorial |
| Command, flag or endpoint | reference, how-to |
| Config option | reference, how-to |
| Internal module | reference, explanation |
| Design decision | explanation, drawn from its ADR |
| Multi-step workflow | how-to, tutorial |

Show the plan as a table. If it has more than five new pages, get a yes before writing.

## Write

Reference first, because it fixes the vocabulary; then explanation, how-to and tutorial. Link each
reference page to its how-to and back. Every page is reachable within two clicks from the README, and
appears in the docs site's navigation if there is one.

Then return to `SKILL.md`, steps 3 to 5.
