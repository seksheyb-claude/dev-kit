---
name: vue-expert-js
description: Use when a Vue 3 project is written in JavaScript, not TypeScript — .js or .mjs files, or <script setup> without lang="ts", with types expressed in JSDoc.
license: MIT
---

# Vue in JavaScript

Load `dev-kit-web:vue-expert` as well for Vue, Pinia, Router, Vite and Nuxt facts.

## Choices for this kind of project

- Stay in JavaScript: no `.ts` files, no `lang="ts"`, ES modules.
- Declare props and emits with the runtime form (`defineProps({ user: { type: Object, required: true } })`). The type-argument form needs TypeScript.
- Type with JSDoc: `@typedef` for shared shapes, `/** @type {import('vue').PropType<User>} */` on `Object` and `Array` props, `@param` and `@returns` on composables and public functions.
- JSDoc types only hold if something checks them: where the project has it, run `vue-tsc --noEmit` with `allowJs` and `checkJs` in `jsconfig.json` or `tsconfig.json`.

TypeScript 7 no longer recognises Closure-style JSDoc such as `function(string): void` or a lone `?` type; write `(s: string) => void` and `any`.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
