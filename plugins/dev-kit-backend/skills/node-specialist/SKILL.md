---
name: node-specialist
description: Use when writing or debugging Node.js backend code — APIs, workers, CLIs, Express or Fastify, streams, event loop and memory problems.
---

# Node Specialist

Read `package.json` (`engines`, `type`) and `.nvmrc` first.

## Versions

| Line | State at the end of 2026 |
|---|---|
| 26 | LTS since October 2026 |
| 24 | maintenance LTS, to April 2028 |
| 22 | maintenance LTS, ends April 2027 |
| 20 and earlier | out of support |

From Node 27 there is one major a year and every one becomes LTS.

- TypeScript runs directly (stable from 24.12) by stripping types: no `enum`, parameter properties or decorators, `tsconfig.json` is ignored, imports name the `.ts` file, and nothing is type-checked.
- `require()` loads ES modules unless they use top-level `await`.
- Node 26 removed `--experimental-transform-types`, the `_stream_*` modules and `http.Server#writeHeader`, and has `Temporal` on by default.
- `node:test` coverage is still behind `--experimental-test-coverage`.
- Express 5: a rejected promise reaches the error handler; wildcards are named (`/*splat`) and give an array; `?` in paths is replaced by braces; `req.body` is `undefined` until parsed. Express 4 support ends December 2027.

## Choices

For new code: `node:test` unless the project already uses Jest or Vitest; Zod for validation (Joi where it already is); Pino or Winston; Argon2id for passwords, bcrypt as fallback; built-in `fetch`; Prisma or Drizzle.

## Traps

- `server.keepAliveTimeout` is 5 s, shorter than most load balancers' idle timeout, which causes intermittent 502s. Set it above theirs.
- `.pipe()` does not forward errors or destroy the other streams; use `pipeline()`.
- An `error` event with no listener crashes the process.
- `fetch` does not reject on HTTP error status and has no short default timeout; pass `AbortSignal.timeout()`, and read or cancel each response body so the connection is freed.
- On `SIGTERM`, stop accepting, finish in-flight work, then close pools, with a deadline.
