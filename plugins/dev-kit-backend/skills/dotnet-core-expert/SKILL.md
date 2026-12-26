---
name: dotnet-core-expert
description: Use when building or upgrading modern .NET services — minimal APIs, Entity Framework Core, authentication, containers, native AOT, moving from .NET 8 or 9.
license: MIT
---

# Dotnet Core Expert

The outcome is a service that fits its target framework, passes `dotnet build` and `dotnet test`, and keeps its HTTP contract across an upgrade. For C# language and general coding rules, load `csharp-developer`.

If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green order: the failing test for a unit comes before its implementation.

## Upgrading

.NET 8 and 9 left support in November 2026. .NET 10 is the LTS; .NET 11 is STS. Both end in November 2028. Read the breaking changes for every version crossed: [.NET](https://learn.microsoft.com/dotnet/core/compatibility/breaking-changes), [ASP.NET Core](https://learn.microsoft.com/aspnet/core/breaking-changes/10/overview), EF Core.

ASP.NET Core 10:

- Cookie authentication returns 401/403 on API endpoints instead of redirecting.
- `WithOpenApi`, `WebHostBuilder`/`WebHost` and `ForwardedHeadersOptions.KnownNetworks` are obsolete.
- Default container images are Ubuntu, not Debian: check `apt` package names in Dockerfiles.

ASP.NET Core 11: the `ConcurrencyLimiter` middleware is removed (use rate limiting), and `Microsoft.OpenApi` is 3.x with OpenAPI 3.2 as the default document version.

EF Core 10: a parameterised collection is sent as several parameters by default, which changes query plans; Azure SQL and compatibility level 170 use the `json` column type, so check the next migration for column type changes.

EF Core 11: the default SQL Server compatibility level is 160; no migrations found now throws; Cosmos DB drops unmapped JSON properties when a document is saved.

## House rules

- Use the built-in `Microsoft.AspNetCore.OpenApi` generator.
- MediatR is commercial for organisations at or above US$5M gross annual revenue (since July 2025). Check eligibility first; otherwise use the `Mediator` source generator, Wolverine or a plain handler.
- Integration tests use `WebApplicationFactory<Program>`.
