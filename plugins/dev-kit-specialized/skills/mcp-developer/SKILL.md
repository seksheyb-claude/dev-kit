---
name: mcp-developer
description: "Use when building, debugging or upgrading MCP (Model Context Protocol) servers or clients: tools, resources, prompts, stdio or Streamable HTTP transport, authorization, the Python or TypeScript SDK."
license: MIT
---

# MCP Developer

Checked 26 December 2026 against <https://modelcontextprotocol.io/specification/2026-07-28> and the SDK repositories. Older examples use a protocol and SDK APIs that have changed.

## Protocol revision 2026-07-28 ("modern")

- **No handshake and no sessions.** `initialize`/`initialized` and `Mcp-Session-Id` are gone. Every request carries its protocol version and client capabilities in `_meta` (`io.modelcontextprotocol/protocolVersion`, `.../clientCapabilities`). Keep cross-call state behind handles the server returns and the client passes as arguments.
- Servers must implement `server/discover`. An unsupported version returns error `-32022` with the supported list.
- Streamable HTTP is POST only: no GET stream, no `Last-Event-ID` resume (a dropped stream loses the request; reissue it). POSTs need `Mcp-Method` and, for tool call, resource read and prompt get, `Mcp-Name` headers. Change notifications come from `subscriptions/listen`.
- Servers no longer send requests. To ask for input they return `resultType: "input_required"` with `inputRequests` and the client retries with `inputResponses`. Every result has a `resultType`.
- **`requestState` is attacker-controlled.** If it affects authorization or behaviour, sign or encrypt it and reject what fails.
- List and resource-read results require `ttlMs` and `cacheScope`. Resource not found is now `-32602`.
- Removed: `ping`, `logging/setLevel`. Tasks moved to an extension. Deprecated: Roots, Sampling, Logging (log to stderr or OpenTelemetry), the old HTTP+SSE transport, OAuth Dynamic Client Registration (use Client ID Metadata Documents).
- Clients must validate the `iss` parameter in authorization responses when present.
- Over HTTP, validate `Origin` (403 if invalid) and bind local servers to 127.0.0.1.

A modern-only server cannot serve a `2025-11-25`-or-earlier client, and the reverse. Decide whether to serve both.

## SDKs

- **Python `mcp` 2.x:** `FastMCP` is now `from mcp.server import MCPServer`; fields are snake_case; `McpError` is `MCPError`; `streamablehttp_client` is removed; port and transport options move to `run()`; sync handlers run on a worker thread. Migration: <https://py.sdk.modelcontextprotocol.io/migration/>. Pin `mcp<2` to stay on 1.x.
- **TypeScript:** v2 is split into `@modelcontextprotocol/server` and `/client` (Node 20+); register with `registerTool`; a codemod does most of the port. Upgrading alone does **not** serve the new revision: use `serveStdio` or `createMcpHandler`, and add Host/Origin validation in front of the latter. v1 is `@modelcontextprotocol/sdk`.
- `@modelcontextprotocol/create-server` is unsupported.
- Test with `npx @modelcontextprotocol/inspector`.

If `docs/global/project/constitution.md` declares Test-First, load `dev-kit-core:testing` and follow its red-green order.
