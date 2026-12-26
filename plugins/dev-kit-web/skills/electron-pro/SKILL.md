---
name: electron-pro
description: Use when building or upgrading an Electron desktop app — main, preload and renderer processes, IPC, context isolation, sandboxing, auto-update, code signing, notarization, installers.
license: MIT
---

# Electron

Only the latest three majors get security fixes, and a new major ships about every 8 weeks. Check the project's version against [the release schedule](https://releases.electronjs.org/schedule), and read [breaking changes](https://www.electronjs.org/docs/latest/breaking-changes) for every major crossed.

## Recent breaking changes

- **42**: the npm package no longer downloads the binary in `postinstall`; it downloads on first run of the `electron` command. CI that expects the binary after install needs `npx install-electron`.
- **44**: `clipboard` is gone from renderers (expose it through IPC). Windows 32-bit, Linux armv7l and macOS 12 are dropped.
- **45**: sandboxed preloads lose the `events`, `timers` and `url` shims and the `Buffer` and `setImmediate` globals.
- **45 deprecates, 46 removes**: synchronous `safeStorage.encryptString`, `decryptString` and `isEncryptionAvailable`. Use the `Async` methods; they decrypt existing data.

## Security

- Keep `contextIsolation` and `sandbox` on and `nodeIntegration` off.
- Expose one narrow function per operation through `contextBridge`. Never expose `ipcRenderer` or a method that takes a channel name, and do not pass the IPC `event` object to renderer callbacks.
- In every `ipcMain` handler, check `event.senderFrame` and validate the arguments.
- Serve local content from a custom protocol (`protocol.handle`), not `file://`. Set a Content Security Policy. Restrict navigation and new windows. Never give `shell.openExternal` untrusted input.
- Set [fuses](https://www.electronjs.org/docs/latest/tutorial/fuses) at package time: turn off `runAsNode`, turn on ASAR integrity and load-only-from-ASAR.

## Shipping

- macOS builds need signing and notarization; auto-update there works only on a signed app.
- The built-in `autoUpdater` has no Linux support. Use the distribution's package manager, or the updater the project's packager provides.
- Test install and update from the previous released version, on each target OS, with the signed artifact.
