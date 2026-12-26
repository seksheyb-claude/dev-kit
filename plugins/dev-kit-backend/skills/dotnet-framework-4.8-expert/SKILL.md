---
name: dotnet-framework-4.8-expert
description: Use when maintaining or migrating .NET Framework 4.x applications — Web Forms, WCF, Windows services, Entity Framework 6, IIS, COM interop.
---

# Dotnet Framework 4.8 Expert

The outcome is a change that runs on the application's existing framework and servers, keeps its behaviour and contracts, and does not start a migration nobody asked for.

## Version facts

- 4.8.1 is the latest .NET Framework. It is a Windows component and is supported as long as the Windows version it runs on.
- 4.6.2 support ends on 12 January 2027.
- The default C# version for every .NET Framework target is 7.3. Newer syntax needs a `LangVersion` override and is not a supported combination: do not add it.

## Traps

- ASP.NET takes its runtime behaviour from `<httpRuntime targetFramework="…">` in `web.config`, not only from the project's target. A retarget that leaves it behind keeps the old behaviour.
- TLS: do not set `ServicePointManager.SecurityProtocol` or pass explicit `SslProtocols`. Target 4.7.1 or later so the operating system chooses; hard-coded values block newer protocols.
- `.Result` or `.Wait()` on a request or UI thread can deadlock.

## Moving to modern .NET

- No app domains, remoting or code access security. `BeginInvoke`/`EndInvoke` on delegates throw.
- WCF servers can move to CoreWCF. Web Forms has no port: rewrite those pages.
- Migrate a large ASP.NET application incrementally, with the new ASP.NET Core application in front of the old one (YARP and the System.Web adapters).
- .NET Upgrade Assistant is deprecated; Microsoft points to GitHub Copilot modernization.
