---
name: csharp-developer
description: Use when writing C# on modern .NET — ASP.NET Core, Entity Framework Core, Blazor, MAUI, SignalR, async code. For .NET Framework 4.8 use dotnet-framework-4.8-expert.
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
- .NET 10 cookie authentication returns 401/403, not a redirect, on API endpoints.
- EF Core 11 throws by default when no migrations are found.

## House rules

- MediatR (since July 2025) and AutoMapper are commercial for organisations at or above US$5M gross annual revenue. Check eligibility before adding either; otherwise use the source-generator `Mediator` package, Wolverine or a plain handler interface.
- Nullable reference types on. Accept and pass on `CancellationToken`. API responses are DTOs, not EF entities.
- Read a generated migration for dropped columns or tables before applying it.
