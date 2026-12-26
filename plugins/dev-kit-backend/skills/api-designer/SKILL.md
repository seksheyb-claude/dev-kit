---
name: api-designer
description: Use when designing or reviewing a REST/HTTP API or writing an OpenAPI spec — resources, versioning, deprecation, pagination, error responses, idempotency, rate limits.
license: MIT
---

# API Designer

The outcome is a contract that fits the project's existing API conventions, with every error and every collection's pagination specified. For an existing API, read its spec and match it.

Lint with `npx @redocly/cli lint openapi.yaml` (it reads OpenAPI 3.2, 3.1, 3.0 and Swagger 2.0). Mock with `npx @stoplight/prism-cli mock openapi.yaml`; Prism 5.16 needs Node 24.18 or later.

## Standards that moved

- **OpenAPI 3.2** (September 2025) adds the `query` operation and `in: querystring`. Check that the project's generators and gateway read it before declaring `openapi: 3.2.x`.
- **3.1 removed `nullable: true`.** Write `type: [string, "null"]`. `exclusiveMinimum` and `exclusiveMaximum` are numbers, not booleans.
- **QUERY is a standard method** (RFC 10008, June 2026): a safe, idempotent request with a body, for searches too large for a URL. Confirm clients, proxies and caches pass it.
- **Errors** are `application/problem+json` (RFC 9457, which replaced 7807).
- **`Deprecation`** (RFC 9745) takes a date written `@<unix-seconds>`, not `true`. `Sunset` (RFC 8594) takes an HTTP date.
- **`Idempotency-Key`** and the **`RateLimit`** header fields are still IETF drafts. Say which draft or vendor convention the API follows.

## Traps

- Offset pagination skips and repeats rows when data changes between pages. A cursor needs a unique, stable sort order, usually the sort column plus the id.
- An idempotency key is stored with a hash of the request, scoped to the caller, and claimed atomically before the work starts; otherwise two concurrent retries both run.
- Adding a value to a response enum breaks clients that switch on it exhaustively.
