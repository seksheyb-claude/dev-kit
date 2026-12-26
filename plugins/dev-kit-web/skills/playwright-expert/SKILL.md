---
name: playwright-expert
description: Use when writing, configuring or debugging Playwright end-to-end tests, including flaky tests, authentication state, network mocking, visual and ARIA snapshots, and CI.
license: MIT
---

# Playwright

Follow the project's existing config, fixtures and page objects, and run tests with its own script.

## House rules

- Locate by role, label, text or test id, not CSS classes. Avoid `first()` and `nth()` unless order is the thing under test.
- No `waitForTimeout()` and no `networkidle`; assert on what the user sees with web-first `expect`. Start `waitForResponse` before the action that triggers it.
- Each test stands alone: its own data, no order dependency.
- Sign in once in a setup project (`dependencies: ['setup']`), save `storageState` under `playwright/.auth/`, and add that directory to `.gitignore`.
- A flaky test is a defect. Find the cause in the trace; do not raise timeouts or retries to hide it.

## Debugging from a terminal

- `npx playwright test <file> --repeat-each=10` to reproduce; `--fail-on-flaky-tests` so a pass on retry still fails.
- `npx playwright trace open <trace.zip>`, then `trace actions` and `trace action <n>` to read a trace without the GUI (1.59+). `--debug=cli` attaches to a running test (1.59+). The HTML report, `--ui` and `page.pause()` need a person.
- In CI: `npx playwright install --with-deps`, `trace: 'on-first-retry'`, upload the report even on failure, and shard with `--shard=1/4` rather than adding workers to a small runner.

## Changes that break older tests

- **1.57**: `page.accessibility` removed. Use `@axe-core/playwright` for accessibility checks.
- **1.58**: `_react`, `_vue` and `:light` selectors removed.
- **1.62**: the headless clipboard is isolated from the system clipboard.
- **1.64**: `--update-snapshots=missing` passes a run that only writes new snapshots.
- **1.65**: unrendered text no longer counts in accessible names and ARIA snapshots; proxy credentials are no longer sent to websites (use `httpCredentials`); Node.js 20 is not tested. The experimental component-testing packages are no longer updated.

[Release notes](https://playwright.dev/docs/release-notes).
