---
name: laravel-specialist
description: Use when building or upgrading a Laravel application — Eloquent, API resources, Sanctum, queues and Horizon, Livewire, Pest or PHPUnit tests.
license: MIT
---

# Laravel Specialist

The outcome is code that matches the installed Laravel and Livewire versions (`composer.lock`) and passes `php artisan test` and, where the project uses it, `./vendor/bin/pint --test`. An older app keeps its own era's structure.

If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green order: the failing test for a unit comes before its implementation.

## Support

10 and 11 are out of security support (11 since March 2026). 12 gets security fixes only, until February 2027. 13 needs PHP 8.3 or later.

## Laravel 11 and later

New apps have no `app/Http/Kernel.php`: register middleware in `bootstrap/app.php`. Upgraded apps may keep the old structure.

## Laravel 13 ([upgrade guide](https://laravel.com/docs/13.x/upgrade))

- `VerifyCsrfToken` is now `PreventRequestForgery` and also checks `Sec-Fetch-Site`.
- The default cache config sets `serializable_classes` to `false`: cached objects must be allow-listed.
- Framework fallback cache, Redis and session names use hyphens; set `CACHE_PREFIX`, `REDIS_PREFIX` and `SESSION_COOKIE` to keep existing keys and sessions.
- `upsert()` with an empty `uniqueBy` throws.
- The `JobAttempted` event has `$exception` in place of `$exceptionOccurred`.

## Livewire

- 3: `dispatch()` replaces `emit()`; `wire:model` is deferred, so live binding needs `.live`; classes live in `App\Livewire`.
- 4: route full pages with `Route::livewire()`; component tags must be closed; `wire:model` ignores events from child elements (`.deep` restores them); `.blur` and `.change` delay the client-side update too (add `.live` for the old behaviour); new components default to single-file.

## Traps

- A queue connection's `retry_after` must exceed the longest job `timeout`, or a running job is given to a second worker.
- Jobs dispatched inside a transaction can run before the commit: use `afterCommit()`.
- Turn on `Model::preventLazyLoading()` outside production to expose N+1 queries.
