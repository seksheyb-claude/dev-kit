---
name: php-pro
description: Use when writing or upgrading PHP — strict typing, PHPStan, PHPUnit or Pest, Symfony, FrankenPHP or Swoole workers. For Laravel application code use laravel-specialist.
license: MIT
---

# PHP Pro

The outcome is code that runs on the project's PHP version (`composer.json` and `composer.lock`) and passes its tests and static analysis. Do not use syntax newer than the lowest PHP the project allows.

## Support at the end of 2026

- PHP 8.2 security support ends on 31 December 2026. 8.3 has security fixes only, until the end of 2027. 8.4 moves to security fixes only after 31 December 2026. 8.5 and 8.6 are in active support.
- Symfony 7.4 is the LTS; 8.x minors are short-lived.
- PHPUnit 13 and Pest 5 need PHP 8.4.

## Version facts

- 8.4: property hooks, asymmetric visibility (`public private(set)`), `array_find`/`array_any`/`array_all`, `#[\Deprecated]`.
- 8.5: the pipe operator `|>`, `clone($obj, [...])`, the `Uri` extension, `#[\NoDiscard]`; destructuring a non-array now warns.
- 8.6: partial function application, `clamp()`; `trim()` also strips form feed.

## House rules

- `declare(strict_types=1)`; PHPStan at level 9 or above (level 10 exists since PHPStan 2.0 and checks implicit `mixed`). Keep a project's existing level and baseline.
- FrankenPHP worker mode is the default long-running runtime; Swoole for coroutine and raw WebSocket servers.

## Worker-mode traps

The application boots once and serves many requests, so static properties, singletons and container services keep state between them: one user's data can reach the next. Reset that state per request and set a request limit per worker to contain leaks.
