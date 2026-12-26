---
name: verify-app
description: Check a change by running the real app and using it. Use when asked to verify that a change works, to prove it in the running app, or before calling user-facing work done.
---

# Verify in the running app

The outcome is a verdict on the change, backed by what the running app did. Run against local or
test data, not production.

## Get the app running

If the project has `.claude/skills/verify/SKILL.md`, follow it.

If not, work out how to build and start the app from its manifests, README, CI config and env
examples. Once it starts and responds, save the recipe to that path so later runs and Claude
Code's own `/verify` use it: frontmatter with `name: verify` and a `description`, then
prerequisites, build, start, how to tell it is up, how to drive it and how to stop it. Record
only steps you ran and saw work, and name required environment variables without their values.

Edit a saved recipe only when it steered a run wrong.

## Use it

Say in a line what the change should do. Then use the app as a person would: a browser for a UI,
requests for an API, commands for a CLI. Check the changed behaviour, then try to break it with
whichever apply: empty and bad input, repeated actions, reload or back, and neighbouring features
that share the code.

## If the app does not start

Report the command and the error. The verdict is "not verified", and passing tests do not change
that.

## Report

- Verdict: works, broken or not verified
- What you ran, in order, and what each step showed: output, status codes, log lines, screenshots
- What you did not exercise

Stop the processes you started.
