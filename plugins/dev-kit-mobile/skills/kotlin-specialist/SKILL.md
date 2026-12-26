---
name: kotlin-specialist
description: Use when writing or upgrading Kotlin — coroutines and Flow, Jetpack Compose, Kotlin Multiplatform, Android Gradle builds, Ktor servers.
license: MIT
---

# Kotlin

Read the Kotlin, Android Gradle Plugin and library versions from the Gradle files and version catalog first.

## Changed

- **Android Gradle Plugin 9** compiles Kotlin itself: remove the `org.jetbrains.kotlin.android` (`kotlin-android`) plugin.
- A Multiplatform library with an Android target uses `com.android.kotlin.multiplatform.library`, not `com.android.library`, on AGP 9.
- **2.4**: context parameters and explicit backing fields are stable.
- **2.5**: the unused-return-value checker is on by default, in check mode. `watchosArm32` and the Intel Apple targets (`macosX64`, `tvosX64`, `watchosX64`) now raise errors.
- Compose strong skipping is on by default since Kotlin 2.0.20; do not add stability annotations without a measurement showing a problem.

## Google Play

- From 31 August 2026 new apps and updates must target API 36 (lower for Wear, Auto, TV and XR).
- Apps targeting API 35 or later must support 16 KB memory pages; from 1 February 2027 updates without it cannot be released. Check native libraries.
- On large screens Android ignores orientation and resizability locks for apps targeting API 36. The opt-out ends at API 37.

## Traps

- `runCatching` and `catch (e: Exception)` swallow `CancellationException`. Rethrow it.
- Collect flows in Compose with `collectAsStateWithLifecycle()`, and share a `ViewModel` flow with `SharingStarted.WhileSubscribed(5_000)`.
- No `GlobalScope`, and no `runBlocking` on a main or request thread. Move blocking calls to `Dispatchers.IO`.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
