---
name: slack-expert
description: "Use for Slack apps: Bolt, Web API, Events API, Block Kit, slash commands, modals, agents in Slack, OAuth, Socket Mode, and Slack code review."
---

# Slack

Checked 26 December 2026 against docs.slack.dev.

## Changed or removed

- `files.upload` stopped working on 12 November 2025; use `files.getUploadURLExternal` + `files.completeUploadExternal` (SDK `filesUploadV2`/`uploadV2`).
- Steps from apps (legacy Workflow Builder steps) were retired; use custom steps.
- Legacy custom bots were discontinued in 2025. Classic apps still work (their shutdown is paused) but cannot be created.
- `assistant_view` is due for deprecation in February 2027; new apps use the agent experience (`agent_view`).
- Bolt for JavaScript 5 needs Node 20+, uses native `fetch` (the `agent` and `clientTls` options are gone) and targets ES2022.

## Traps

- Commercially distributed apps outside the Marketplace get 1 request per minute and 15 messages per request on `conversations.history` and `conversations.replies` (new installs since May 2025). Internal apps are not affected.
- Acknowledge within 3 seconds, then do the work. Events are redelivered: deduplicate by `event_id`.
- Verify the request signature over the raw body, and reject old timestamps.
