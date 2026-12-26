---
name: swift-expert
description: Use when building or upgrading Swift and SwiftUI apps for Apple platforms — Swift concurrency and actors, Swift 6 language mode, Xcode builds, testing.
license: MIT
---

# Swift

Read the Swift tools version, language mode, deployment target and concurrency build settings first: the same code means different things under different settings.

## Concurrency settings

- Default actor isolation (`SWIFT_DEFAULT_ACTOR_ISOLATION`, or `.defaultIsolation(MainActor.self)` in a package, Swift 6.2+) may make unannotated code `@MainActor`.
- With `NonisolatedNonsendingByDefault` (Swift 6.2+), a `nonisolated async` function runs on the **caller's actor**, not the global executor. Mark work that must leave the main actor `@concurrent`.
- Do not silence a data-race error with `@unchecked Sendable` or `nonisolated(unsafe)` without stating what protects the state.

## Platform

- App Store uploads need Xcode 26 or later with the version 26 SDKs or newer (since 28 April 2026). See [upcoming requirements](https://developer.apple.com/news/upcoming-requirements/).
- Xcode 27 ships Swift 6.4, runs only on Apple silicon Macs, and replaces Simulator with Device Hub.
- UIKit apps built with the iOS 27 SDK must use the scene life cycle, and iPhone apps become resizable; do not assume a fixed screen size.

Use availability checks for anything newer than the deployment target, and Swift Testing for new unit tests where the project's toolchain has it.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
