---
name: shopify-expert
description: Use when building or fixing Shopify themes (Liquid, sections, theme blocks), apps (shopify.app.toml, auth, webhooks), checkout UI extensions, Shopify Functions, or Hydrogen and Storefront API storefronts.
license: MIT
---

# Shopify

Shopify changes on a calendar. Check the [developer changelog](https://shopify.dev/changelog) and the schema for the project's API version before writing; do not copy a version from memory.

## API versions

A version ships each quarter (`YYYY-01`, `-04`, `-07`, `-10`) and is supported for at least 12 months. A retired version does not fail: Shopify falls forward to a newer one, so check the `X-Shopify-Api-Version` response header. See the [schedule](https://shopify.dev/docs/api/usage/versioning). Shopify CLI refuses to deploy extensions targeting versions older than 12 months.

## Apps

- The REST Admin API is legacy. New public apps must use GraphQL only.
- Offline access tokens must expire and be refreshed: for public apps created since April 2026 and all apps created since December 2026. **Public apps still on non-expiring offline tokens are delisted and blocked from new installs on 1 January 2027** ([offline tokens](https://shopify.dev/docs/apps/build/authentication-authorization/access-tokens/offline-access-tokens)).
- Embedded apps use managed installation and token exchange, not the redirect OAuth flow.
- The app template is React Router (`@shopify/shopify-app-react-router`); the Remix template is its predecessor. In an embedded app use the router's `Link` and the `redirect` returned by `authenticate.admin`, or the iframe breaks.
- Declare webhooks in `shopify.app.toml` rather than registering them in `afterAuth`. Verify the HMAC of anything you receive yourself.
- Polaris React is deprecated; use Polaris web components.
- `shopify app dev` tunnels through Cloudflare by default, not ngrok.

## Checkout

- Shopify Scripts stopped running on 30 June 2026. Use Functions.
- `checkout.liquid` and additional scripts no longer work on the Thank you and Order status pages. Use UI extensions and web pixels.
- From API version 2025-10, UI extensions use Preact and Polaris web components (`<s-button>`), not the React components. A compiled bundle is limited to 64 KB (128 KB for full-page customer account extensions).
- Use the Discount Function API (one function for product, order and shipping discounts); the separate product and order discount APIs are deprecated.

## Themes and headless

- Run `shopify theme check` before every push. `shopify theme push` to a live theme needs the user's yes.
- Liquid is unversioned and can change at any time.
- Hydrogen is built on React Router, not Remix.
