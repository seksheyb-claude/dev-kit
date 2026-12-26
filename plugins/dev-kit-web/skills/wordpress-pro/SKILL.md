---
name: wordpress-pro
description: Use when building or fixing WordPress themes, plugins, blocks or block patterns, REST API endpoints, or WooCommerce extensions, including ACF, hooks, security and performance work.
license: MIT
---

# WordPress

Find what the site runs first: WordPress, PHP, WooCommerce (`wp core version`, `wp --info`, `wp plugin list`), and the plugin's `Requires at least` and `Requires PHP` headers. Code to those.

## Versions

- Core needs PHP 7.4 at least (7.2 and 7.3 were dropped in 7.0) and recommends 8.3 or later. PHP 8.2 security support ends on 31 December 2026.
- **6.7**: calling translation functions before `init` raises a "doing it wrong" notice.
- **6.8**: user passwords are bcrypt, not phpass. Use `wp_check_password()` and `wp_hash_password()`, never your own comparison.
- **6.9**: Abilities API (`wp_register_ability()` on `wp_abilities_api_init`) exposes plugin actions to agents. Give each a permission check.
- **7.0**: AI Client (`wp_ai_client_prompt()`), with providers set up under Settings > Connectors; do not ship your own key field. PHP-only blocks: `register_block_type()` with `supports => [ 'autoRegister' => true ]` and a `render_callback`.
- **7.0**: the post editor is iframed when every block in the content uses Block API version 3 or later. Editor scripts and styles that reach into the admin document break inside it.
- **7.2**: a `local` environment with no `WP_DEBUG` set now turns it on, and errors display.

## WooCommerce

- Orders live in their own tables (HPOS, the default for new stores since 8.2). Use `wc_get_order()`, `wc_get_orders()` and the order's `*_meta_data()` methods with `save()`; `get_post_meta()` on an order reads stale or nothing. Declare compatibility with `FeaturesUtil::declare_compatibility( 'custom_order_tables', __FILE__, true )` on `before_woocommerce_init`.
- New stores get the block cart and checkout (since 8.3). PHP hooks and `woocommerce_checkout_fields` customisations for the classic checkout do not carry over. Add fields with `woocommerce_register_additional_checkout_field()` on `woocommerce_init`, and test on whichever checkout the store uses.

## Always

- Sanitize input (`wp_unslash` first), escape at output, `$wpdb->prepare()` every query with variables.
- A nonce is not authorisation: check `current_user_can()` too. Every REST route needs a real `permission_callback`.
- Never edit core or a third-party plugin in place. Back up before a database search-replace (`wp search-replace --dry-run` first).
- Check with `phpcs --standard=WordPress` if the project has WPCS.

If `docs/global/project/constitution.md` declares a Test-First/TDD principle, load `dev-kit-core:testing` and write the failing test before the code.
