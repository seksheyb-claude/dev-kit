---
name: fullstack-guardian
description: Use when one feature spans frontend and backend, such as an API endpoint with its UI, a form that saves data, or a flow from database to screen. Keeps the contract between both ends and the security at each layer consistent.
license: MIT
metadata:
  version: "2.0.0"
  domain: security
  triggers: fullstack, full stack, frontend and backend, end-to-end feature, API with UI
  role: expert
  scope: implementation
  output-format: code
  related-skills: specify, testing, cso, architecture-designer, react-expert, typescript-pro
---

# Full-stack feature

The outcome is one working path from screen to database and back, in which both ends agree on the contract and the
server decides what is allowed. The lane skills own their frameworks; this skill owns the seam between them.

## Start from

- The spec's acceptance criteria. If there is no spec and the behaviour is not clear, use `dev-kit-core:specify`.
- The project's existing endpoint, client call and form that come closest. Follow their patterns.
- `docs/global/project/SECURITY.md`, and the plan's `<threat_model>` rows for this feature, if they exist.
  `security-auditor` later checks that each row is in the code, at every entry point.
- `docs/global/project/constitution.md`. If it has a Test-First or TDD principle, `dev-kit-core:testing` sets the
  order of work.

## Agree on the contract first

Before you build either end, settle the request, the response, each error with its status, and which fields never
leave the server. Put the types in one place that both ends use: a shared schema, or types generated from the API
description. Two hand-written copies drift apart.

## Security at the seam

- The server checks identity and ownership on every route, also when the UI hides the button.
- Validate on the server. Client validation is for the user's convenience only.
- Choose the response fields explicitly. Never return a database row as it is.
- An error tells the user what to do, and does not show internals or whether an account exists.
- Log failed logins and refused access, without passwords or tokens.

A security decision that is costly to reverse gets an ADR through `dev-kit-core:architecture-designer`.

## Done when

- The UI handles loading, empty, validation error, not signed in, not allowed and server failure.
- Tests cover the endpoint, including a second user who must be refused, and the UI against the real contract.
- You ran the feature through the real app (`dev-kit-core:verify-app`) and saw the data arrive.

Report the files for each end, the contract, how each threat row was handled, and new settings or migrations.
