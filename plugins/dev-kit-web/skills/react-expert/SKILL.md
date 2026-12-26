---
name: react-expert
description: Use when building, debugging or upgrading React components — hooks, state, React 19 features, React Server Components, React Compiler, performance, testing, class-to-hooks migration.
license: MIT
---

# React

Read the React version and the framework first; in a Next.js app, load `dev-kit-web:nextjs-developer` too.

## React 19

- **Silently ignored**: `propTypes`, and `defaultProps` on function components. Use default parameters.
- **Removed**: string refs, `ReactDOM.render` (use `createRoot`), `react-test-renderer/shallow`. `react-test-renderer` is deprecated; test with Testing Library.
- `ref` is an ordinary prop, so new code needs no `forwardRef`.
- Forms have `action`, `useActionState`, `useOptimistic` and `useFormStatus`; `use()` reads a promise or context. Do not create the promise passed to `use()` during a client render.
- **19.2**: `<Activity>` hides UI while keeping its state; `useEffectEvent` reads fresh values inside an Effect without re-running it.
- **19.3**: `<ViewTransition>` and Fragment refs are stable.

## React Compiler

1.0 memoizes automatically. Check whether the build enables it. If it does, do not add `useMemo`, `useCallback` or `memo` by habit; keep them where you need to control identity. If it does not, measure before memoizing.

## Server Components

Releases 19.0.0–19.0.3, 19.1.0–19.1.4 and 19.2.0–19.2.3 of the `react-server-dom-*` packages have serious vulnerabilities, including remote code execution. Use 19.0.4, 19.1.5, 19.2.4 or later, and run the package manager's audit. Treat every Server Function as a public endpoint: authorise and validate inside it.

Create React App is deprecated; start new apps with a framework or Vite.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
