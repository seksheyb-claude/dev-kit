---
name: nextjs-developer
description: Use when building, upgrading or deploying a Next.js app — App Router, React Server Components, Server Actions, caching, proxy/middleware, next/image, self-hosting.
license: MIT
---

# Next.js

Read the installed version in `package.json` first. If `node_modules/next/dist/docs/` exists, it holds the docs for that version; prefer them to memory. To upgrade to 16, run `npx @next/codemod@canary upgrade latest`, plus `next-async-request-api` if the code still reads request APIs synchronously.

## Changed in 16

- Synchronous `params`, `searchParams`, `cookies()`, `headers()` and `draftMode()` are gone. Await them, including `params` in `route.ts` and metadata and image files. `npx next typegen` gives `PageProps<'/blog/[slug]'>`, `LayoutProps` and `RouteContext`.
- `middleware.ts` is deprecated for `proxy.ts` (export `proxy`). `proxy` runs on Node.js only; stay on `middleware` if you need the edge runtime.
- Turbopack is the default for `dev` and `build`. A build with a custom `webpack` config fails unless you port it or pass `--webpack`.
- `next lint` is removed and `build` no longer lints. AMP is removed.
- `revalidateTag(tag)` needs a second argument (`revalidateTag(tag, 'max')`). In a Server Action that must show its own write, use `updateTag(tag)`.
- Every parallel route slot needs `default.js`, or the build fails.
- `next/image`: `qualities` defaults to `[75]`, `minimumCacheTTL` to 4 hours, redirects to 3, local IPs are blocked, local sources with query strings need `images.localPatterns`, and `images.domains` is deprecated for `remotePatterns`.
- Minimums: Node.js 20.9, TypeScript 5.1.

## Caching

- `fetch` is **not** cached by default. The default fetches once during `next build` for a route that prerenders, so a page can look live in `dev` and be frozen in production. Say what you want: `cache: 'force-cache'`, `cache: 'no-store'` or `next: { revalidate }`.
- With `cacheComponents: true`, cache with the `'use cache'` directive, `cacheLife()` and `cacheTag()`, and put uncached reads inside `<Suspense>`. The `experimental.ppr` flag is gone. Check which model the project is on before writing cache code.

## Traps

- A Server Action is a public POST endpoint. Authenticate, authorise and validate inside each one; hiding the button or checking in `proxy` is not enough.
- `output: 'standalone'` does not copy `public/` or `.next/static/` next to `server.js`.
- React Server Components had a remote code execution flaw in December 2025. Run the package manager's audit and keep `next` and `react` patched.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
