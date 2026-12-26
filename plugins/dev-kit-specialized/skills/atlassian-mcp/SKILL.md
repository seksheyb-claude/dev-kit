---
name: atlassian-mcp
description: "Use for Jira and Confluence through MCP or their APIs: JQL and CQL, work items, pages, sprints, authentication setup."
license: MIT
---

# Atlassian

Checked 26 December 2026.

## Servers

- Cloud: Atlassian's remote server `https://mcp.atlassian.com/v2/mcp` (OAuth 2.1; API token optional). v1 clients are switched to v2 tools from 1 March 2027. v2 exposes discovery-and-execute tools; `?tools=all` lists every tool.
- Data Center or self-hosted: the community `mcp-atlassian` server (`uvx mcp-atlassian`), tokens from the environment or a secrets manager.

## Traps

- Jira Cloud `/rest/api/3/search` is being removed. Use `/rest/api/3/search/jql`, which pages with `nextPageToken`.
- Read the tool list the server actually offers before naming a tool.

## Rules

- Try a query with a small result limit before a bulk run.
- Confirm with the user before any write or bulk change to real Jira or Confluence data.
