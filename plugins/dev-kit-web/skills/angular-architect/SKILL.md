---
name: angular-architect
description: Use when building or upgrading an Angular app — standalone components, signals, zoneless change detection, Signal Forms, routing, RxJS, NgRx, Vitest testing.
license: MIT
---

# Angular

Read the Angular version in `package.json` first: the defaults below depend on it. Upgrade with `ng update`, one major at a time. Angular 20 and older are out of support.

## Changed in 21

- Zoneless is the default. An app that still relies on Zone.js must add `provideZoneChangeDetection()`; the update migration does this.
- New CLI projects test with Vitest. Karma still works for existing ones.

## Changed in 22

- A component with no `changeDetection` is now **OnPush**. State mutated in place, or set in a callback without a signal or `markForCheck()`, no longer renders. `ChangeDetectionStrategy.Eager` keeps the old behaviour, and the migration adds it where needed.
- `HttpClient` uses `fetch` by default; `withFetch()` is deprecated. Upload progress needs `provideHttpClient(withXhr())`.
- Router `paramsInheritanceStrategy` defaults to `'always'`, so child routes see all parent params.
- Signal Forms, `resource` APIs and Angular Aria are stable.
- TypeScript 6.0 is required (not 5.9, and not 7). Node.js `^22.22.3`, `^24.15.0` or 26.
- `ComponentFactoryResolver`, `createNgModuleRef`, `provideRoutes()` and the Hammer.js integration are removed.

## House rules

- Standalone components and signals for new code. Signal Forms for new forms on 22 or later.
- Unsubscribe with `takeUntilDestroyed` or the `async` pipe.
- Keep the project's state approach. Do not add NgRx to an app that manages without it.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
