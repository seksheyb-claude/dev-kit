---
name: javascript-pro
description: Use when writing, debugging or refactoring JavaScript — async code, ES modules and CommonJS interop, browser APIs, Node.js runtime behaviour. Not for TypeScript types.
license: MIT
---

# JavaScript

Check `package.json` (`type`, `engines`, `browserslist`) and match the project's module system and test runner. Use only syntax the oldest target runs.

## Node.js

- 20 and older are out of support. 22 ends April 2027, 24 April 2028, 26 April 2029. From 27 there is one major a year and each becomes LTS.
- `require()` loads ES modules (20.19+, 22.12+), but throws `ERR_REQUIRE_ASYNC_MODULE` if the graph uses top-level `await`.
- `.ts` files run directly where type stripping is on (22.18+, 23.6+): no type checking, `tsconfig.json` is ignored, imports need the `.ts` extension and `import type`, and nothing under `node_modules`. `enum` and other syntax that emits code fails; 26 removed `--experimental-transform-types`.
- 26 enables `Temporal` and removes `res.writeHeader()` and the `_stream_*` modules.

## Traps

- `fetch` resolves on HTTP errors; check `response.ok`. Give outbound calls `AbortSignal.timeout()`.
- `array.forEach(async …)` waits for nothing. Use `for…of` or `Promise.all`, and limit concurrency for large sets.
- `Promise.all` rejects on the first failure and leaves the rest running; use `allSettled` when each result matters.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
