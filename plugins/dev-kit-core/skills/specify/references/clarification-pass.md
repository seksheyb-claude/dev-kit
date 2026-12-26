# Clarification Pass

The last check before approval, and the entry point for "clarify the spec". The readiness checklist
finds missing sections; this pass finds what a complete-looking spec still leaves open. Results go into
the spec itself.

Called directly, use the spec the user names, or the most recently changed one under
`docs/milestones/<M>/specs/`. If there is none, run the interview first.

## 1. Scan

Mark each category Clear, Partial or Missing. Keep the map to yourself.

| Category | Look for |
|---|---|
| Scope and behaviour | goals, explicit out of scope, differences between user roles |
| Data | entities, relationships, identity and uniqueness, state changes, volume |
| Interaction | main journeys, error, empty and loading states, accessibility, languages |
| Quality targets | performance, scale, availability, logging and metrics, security, privacy, compliance |
| Integrations | outside services and how they fail, formats, protocols, versions |
| Edge cases | negative paths, rate limits, conflicts such as two edits at once |
| Constraints | technical limits, trade-offs, rejected alternatives |
| Terms | one name for each thing |
| Completion | acceptance criteria that can be tested |
| Leftovers | TODOs, `[NEEDS CLARIFICATION]` markers, vague words such as "robust" with no number |

## 2. Ask

Ask at most five questions in total, highest impact times uncertainty first. Include every remaining
marker. A question qualifies only if the answer changes architecture, data, tests, user experience,
operations or compliance. Leave out matters of style and anything the plan should decide.

Put questions that belong together in one message, and hold back one that depends on an earlier answer.
Each has two to five options with your recommendation and a one-line reason, or a suggested short
answer. The user can accept all recommendations at once, or stop at any time.

If nothing qualifies, say "No critical ambiguities detected" and go on.

## 3. Write the answers in

After each reply, save the spec:

- Under `## Clarifications` (after the overview; create it if missing), in `### Session YYYY-MM-DD`,
  add `- Q: <question> → A: <answer>`.
- Change the section the answer affects: a requirement, story, entity, target, Error Handling row or
  term. Replace the statement it overrules, so that no contradiction remains.
- Those two headings are the only new ones. Leave unrelated sections as they are.

Then go through `checklists/requirements.md` again, if it exists, and change only the boxes whose
result changed.

## 4. Report

List the questions answered, the sections changed, boxes that became ticked or unticked, and each
category that is still Partial or Missing, marked as deferred to the plan or as an open risk.
