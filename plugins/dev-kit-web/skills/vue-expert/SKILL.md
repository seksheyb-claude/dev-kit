---
name: vue-expert
description: Use when building or upgrading Vue 3 or Nuxt apps — Composition API, composables, Pinia, Vue Router, Vite config, SSR, Quasar or Capacitor mobile builds — in TypeScript or plain JavaScript.
license: MIT
---

# Vue and Nuxt

Read the versions in `package.json` first. Use `<script setup>` and the Composition API for new code, in the language the project already uses.

## Vue

- **3.5**: variables destructured from `defineProps()` are reactive. Pass a getter (`() => count`), not the variable, to `watch` or a composable. Also `useTemplateRef()`, `useId()`, `onWatcherCleanup()`.
- **3.6** (Vapor mode) is still a release candidate; do not move a project to it without being asked.

## Ecosystem majors

- **Vite 8** bundles with Rolldown and Oxc, not Rollup and esbuild. `optimizeDeps.esbuildOptions` is deprecated for `rolldownOptions`; check custom plugins and build options against the [migration guide](https://vite.dev/guide/migration).
- **Pinia 4** is ESM only, and `@vue/devtools-api` must be installed beside it.
- **Vue Router 5** merges `unplugin-vue-router` (file-based routing) into the core. Coming from Router 4 without the plugin, nothing breaks.
- **Capacitor 9** includes the Cordova layer only when a Cordova plugin is installed. Run `npx cap migrate` and check the Android Gradle files.

## Nuxt

Nuxt 3 reached end of life on 31 July 2026. Changes in 4 that fail quietly ([upgrade guide](https://nuxt.com/docs/4.x/getting-started/upgrade)):

- App code lives in `app/` and `~` points there; `server/`, `shared/`, `public/` and `modules/` stay at the root.
- `data` from `useFetch` and `useAsyncData` is a `shallowRef`: mutating a nested property renders nothing. Replace the value, or pass `deep: true`.
- `data` and `error` default to `undefined`, not `null`.
- With `immediate: false`, `pending` is `false` until the first request, and a changed key does not fetch until you have called `execute`. Branch on `status`.
- Calls sharing a key share one `data`, so give different requests different keys.

For SSR, keep per-request state out of module scope: use `useState` or a Pinia store.

## Projects in JavaScript

- Stay in JavaScript: no `.ts` files, no `lang="ts"`. Declare props and emits in the runtime form (`defineProps({ user: { type: Object, required: true } })`); the type-argument form needs TypeScript.
- Type with JSDoc: `@typedef` for shared shapes, `/** @type {import('vue').PropType<User>} */` on `Object` and `Array` props. It only holds if something checks it: `vue-tsc --noEmit` with `allowJs` and `checkJs`.
- TypeScript 7 no longer reads Closure-style JSDoc such as `function(string): void`; write `(s: string) => void`.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
