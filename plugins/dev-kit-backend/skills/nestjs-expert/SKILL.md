---
name: nestjs-expert
description: Use when building or upgrading a NestJS application — modules, providers, controllers, guards, pipes, DTO validation, persistence, tests.
license: MIT
---

# NestJS Expert

The outcome is code that fits the installed NestJS version and the project's choices of ORM, validation and test runner.

If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green order: the failing test for a unit comes before its implementation.

## NestJS 12

Upgrade with `nest upgrade` (`--dry-run` first); [migration guide](https://docs.nestjs.com/migration-guide).

- Packages are ESM. A CommonJS app keeps working through `require(esm)` on Node 20.19+ or 22.12+; AWS Lambda needs `NODE_OPTIONS=--experimental-require-module`. The CLI generators need Node 22.22.3+, 24.15+ or 26.
- Jest loads the v12 packages only on Node 24.9+. New ESM projects use Vitest.
- `@Body()`, `@Query()` and `@Param()` take a Standard Schema (`{ schema }`), enforced only once `StandardSchemaValidationPipe` is registered. `ValidationPipe` with `class-validator` still works.
- `@nestjs/config` `validationSchema` takes any Standard Schema; Joi needs 18+, with its options under `validationOptions.libraryOptions`.
- Lifecycle hooks run by hierarchy level, so their order can change. A subclass that declares its own constructor must repeat `@Optional()`.
- GraphQL subscriptions need `graphql-ws`. Terminus `HealthIndicator` and `HealthCheckError` are gone; use `HealthIndicatorService`.

## Persistence

For new projects use Prisma or Drizzle; keep TypeORM where the project has it.

- Prisma 7 requires a driver adapter such as `@prisma/adapter-pg`.
- Prisma 8 is a different client API with new packages. Do not bump 6 or 7 to it in passing; follow the [upgrade guides](https://www.prisma.io/docs/guides/upgrade-prisma-orm).
- TypeORM 1.0 removed `Connection`, `getRepository()` and the other globals, `findByIds` and `findOneById`, and needs `mysql2` and `better-sqlite3`. Run `npx @typeorm/codemod v1 src/`.

## Traps

- `ValidationPipe` keeps unknown properties unless `whitelist: true`.
- A request-scoped provider makes everything that depends on it request-scoped.
- Guards run before pipes, so a guard sees the unvalidated body.
