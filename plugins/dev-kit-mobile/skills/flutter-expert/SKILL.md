---
name: flutter-expert
description: Use when building, upgrading or debugging a Flutter or Dart app — widgets, Riverpod or Bloc state, GoRouter navigation, performance, iOS and Android builds.
license: MIT
---

# Flutter

Run `flutter --version` and read `pubspec.yaml` first. Keep the project's state management and router. Check [breaking changes](https://docs.flutter.dev/release/breaking-changes) for each release crossed; `dart fix --apply` does many migrations.

## Recent releases

- **3.38**: Android's default page transition is predictive back; a `SnackBar` with an action no longer auto-dismisses.
- **3.41**: iOS apps use the UIScene life cycle. Apps built with Xcode 27 that do not adopt it fail at launch; unmodified `AppDelegate`s migrate automatically, custom ones by hand.
- **3.44**: Android Gradle Plugin 9 uses built-in Kotlin; projects and plugins that apply `kotlin-android` must migrate.
- **3.50**: the Material and Cupertino libraries inside the framework are deprecated for the `material_ui` and `cupertino_ui` packages (`dart fix --apply --code=migrate_design_widgets`). `go_router` 18 moved to them.

## Riverpod 3

[Migration guide](https://riverpod.dev/docs/3.0_migration).

- Failing providers **retry automatically**; set `retry` to stop it.
- Providers in widgets that are out of view are paused.
- Using `ref` after an `await` on a disposed provider throws; check `ref.mounted`.
- Updates are filtered with `==`, so a mutated object that is equal to itself rebuilds nothing.
- `StateProvider`, `StateNotifierProvider` and `ChangeNotifierProvider` need the `legacy.dart` import; write new code with `Notifier` and `AsyncNotifier`.

## Traps

- After an `await`, check `mounted` before using a `BuildContext`.
- Do not create a `Future` or `Stream` inside `build()` for a builder widget; it restarts on every rebuild.
- Measure performance in profile mode on a device, not in debug.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
