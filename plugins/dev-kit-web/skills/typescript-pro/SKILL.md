---
name: typescript-pro
description: Use when writing advanced TypeScript types, configuring tsconfig, upgrading to TypeScript 6 or 7, or sharing types across a full stack.
license: MIT
---

# TypeScript

Check the installed version and `tsconfig.json` first.

## 6.0 changed the defaults

`strict` is on, `module` is `esnext`, `target` follows the current ECMAScript year, `noUncheckedSideEffectImports` is on, and two more break builds:

- `types` defaults to `[]`. Missing globals such as `process` or `describe` mean you must list them (`"types": ["node"]`).
- `rootDir` defaults to the config's directory. Set it if output paths moved.

## 7.0 is the native compiler

6.0 deprecations are errors: `target: es5`, `downlevelIteration`, `moduleResolution` `node`/`node10`/`classic`, `module` `amd`/`umd`/`system`/`none`, `baseUrl` (write `paths` relative to the project), and `esModuleInterop: false`.

7.0 has no programmatic API and 7.1 ships a different one, so tools built on the old API stay on 6.0: typescript-eslint and the Angular compiler among them. Check a tool's peer range before upgrading. To run both, alias `typescript` to `npm:@typescript/typescript6` as the [7.0 announcement](https://devblogs.microsoft.com/typescript/announcing-typescript-7-0/) describes.

## House rules

- No `any` or `as` to silence an error; take `unknown` and narrow. Validate data that crosses a boundary at run time.
- Use `satisfies` to check a value without widening it, discriminated unions for state, and `import type` for type-only imports.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
