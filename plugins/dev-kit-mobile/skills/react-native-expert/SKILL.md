---
name: react-native-expert
description: Use when building, upgrading or debugging a React Native or Expo app — Expo Router, native modules, lists, animations, storage, safe areas, iOS and Android builds.
license: MIT
---

# React Native and Expo

Read the React Native and Expo SDK versions first. Add native libraries with `npx expo install`, check a project with `npx expo-doctor`, and upgrade one SDK at a time with its changelog.

## React Native

- **New Architecture only from 0.82**; `newArchEnabled=false` is ignored.
- **0.81** deprecated `SafeAreaView` from `react-native` (it is iOS only). Use `react-native-safe-area-context`. Android apps targeting 16 cannot opt out of edge-to-edge, so test insets and the keyboard on both platforms.
- **0.85** removed `StyleSheet.absoluteFillObject`.
- **0.87** removed `InteractionManager` (use `requestIdleCallback`) and the `StatusBar` `backgroundColor` and `translucent` props, made the Strict TypeScript API the default (deep imports stop type-checking), and moved the Jest preset out of `react-native/jest-preset` to its own package. It needs Node.js 22.13+.

## Expo

- **SDK 55** dropped the legacy architecture.
- **SDK 56**: Expo Router no longer supports imports from `@react-navigation/*`; a codemod rewrites them. `expo-av` is no longer patched: use `expo-audio` and `expo-video`.
- **SDK 58** (React Native 0.88) is built for iOS 27, which requires the scene life cycle and makes iPhone apps resizable.

## Libraries that changed

- **Reanimated 4**: New Architecture only. The Babel plugin is `react-native-worklets/plugin`, `runOnJS(fn)(x)` is `scheduleOnRN(fn, x)`, and `useAnimatedGestureHandler` is gone.
- **FlashList 2**: New Architecture only; needs no size estimates, so drop `estimatedItemSize`.
- **AsyncStorage 3**: `createAsyncStorage(name)` creates separate stores, and the default export still reads the old v2 data. Callbacks and merge are removed; `multiGet` is `getMany`.

Keep tokens and secrets in secure storage (`expo-secure-store` or the keychain), never AsyncStorage or the JS bundle. Test on real devices with a release build.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
