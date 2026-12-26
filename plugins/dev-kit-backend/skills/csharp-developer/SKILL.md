---
name: csharp-developer
description: Use when writing C# on modern .NET — ASP.NET Core, minimal APIs, Entity Framework Core, Blazor, MAUI, SignalR, native AOT — or upgrading from .NET 8 or 9. For .NET Framework 4.8 use dotnet-framework-4.8-expert.
license: MIT
---

# C# Developer

The outcome is code that fits the project's target framework and builds with no new warnings. Check `TargetFramework`, `LangVersion` and `global.json` first; the target framework sets the C# version.

If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green order: the failing test for a unit comes before its implementation.

## Version facts

- .NET 10 is LTS and .NET 11 is STS; both are supported until November 2028. .NET 8 and 9 left support in November 2026.
- C# 14 (`net10.0`): the `field` keyword, extension members, `?.=` assignment. Span parameters now take part in overload resolution, so a recompile can bind a different overload.
- C# 15 (`net11.0`): union types, `closed` hierarchies, extension indexers, `with(...)` arguments in collection expressions.
- .NET 10 `BackgroundService` runs all of `ExecuteAsync` on a background thread; code before the first `await` no longer holds up startup. In .NET 11, a failed `BackgroundService` makes `IHost.RunAsync` and `StopAsync` throw.

## Upgrading

Keep the HTTP contract across an upgrade. Read the breaking changes for every version crossed: [.NET](https://learn.microsoft.com/dotnet/core/compatibility/breaking-changes), [ASP.NET Core](https://learn.microsoft.com/aspnet/core/breaking-changes/10/overview), EF Core.

ASP.NET Core 10:

- Cookie authentication returns 401/403 on API endpoints instead of redirecting.
- `WithOpenApi`, `WebHostBuilder`/`WebHost` and `ForwardedHeadersOptions.KnownNetworks` are obsolete.
- Default container images are Ubuntu, not Debian: check `apt` package names in Dockerfiles.

ASP.NET Core 11: the `ConcurrencyLimiter` middleware is removed (use rate limiting), and `Microsoft.OpenApi` is 3.x with OpenAPI 3.2 as the default document version.

EF Core 10: a parameterised collection is sent as several parameters by default, which changes query plans; Azure SQL and compatibility level 170 use the `json` column type, so check the next migration for column type changes.

EF Core 11: the default SQL Server compatibility level is 160; no migrations found now throws; Cosmos DB drops unmapped JSON properties when a document is saved.

## House rules

- MediatR (since July 2025) and AutoMapper are commercial for organisations at or above US$5M gross annual revenue. Check eligibility before adding either; otherwise use the source-generator `Mediator` package, Wolverine or a plain handler interface.
- Nullable reference types on. Accept and pass on `CancellationToken`. API responses are DTOs, not EF entities.
- Read a generated migration for dropped columns or tables before applying it.
- Use the built-in `Microsoft.AspNetCore.OpenApi` generator. Integration tests use `WebApplicationFactory<Program>`.
