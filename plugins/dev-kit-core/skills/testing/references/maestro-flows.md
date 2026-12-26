# Maestro flows (mobile E2E)

For native and hybrid mobile apps. A web app or PWA in a browser belongs to Playwright. In a project with both, each flow goes to the surface it runs on.

## Files

Flows live in `e2e/maestro/`, one scenario per file, named for what it verifies: `checkout-golden-path.yaml`, not `cart-screen.yaml`. Keep golden paths and edge cases in separate files, so that one failure does not hide the other, and tag them so CI can choose a subset.

```yaml
# e2e/maestro/checkout-golden-path.yaml
appId: com.example.app
name: Checkout, golden path
tags:
  - golden
---
- launchApp:
    clearState: true
- tapOn:
    id: "product-card-0"
- tapOn: "Add to Cart"
- assertVisible: "1 item in cart"
- tapOn: "Checkout"
- inputText: "4242 4242 4242 4242"
- tapOn: "Pay"
- assertVisible: "Order confirmed"
```

- Start from a known state (`clearState: true`, a seeded account). A flow must not depend on what the previous one left.
- Put shared setup such as login in its own flow file and call it with `runFlow`.
- Assert at each step that matters, not only at the end, so a failure points to the right step.

## Which flows to write

Always one golden path for each changed primary user flow. Add an edge case only where it is real for that flow, and note the ones you left out and why.

| Edge case | When | What to assert |
|---|---|---|
| Signed out | The flow needs sign-in | The app shows sign-in, not the protected screen. Clear the session explicitly |
| Empty state | The screen depends on data | The empty message and next action appear |
| Network error or offline | The flow calls the network | A clear error, no hang or crash |
| Permission denied | The flow needs a device permission | The app says what is unavailable and how to grant it |

Simulating offline usually needs a switch in the app itself. If the project has none, report that as a gap; do not invent one.

## Selectors

In order of preference: an accessibility or test ID set by the app, visible text when the wording is itself the contract, then index or coordinates as a last resort. Report each last resort as something to fix in the app. Rely on Maestro's built-in waiting, not on fixed delays.

## Reporting

A changed primary flow without a golden path is a coverage gap: list it in `missing_coverage` with a one-line reason. A flow that could not run, because there is no simulator or device, is "could not determine", not failed.
