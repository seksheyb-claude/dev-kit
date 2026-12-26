---
name: django-expert
description: Use when building or upgrading Django or Django REST Framework — models, ORM queries, serializers, views, auth, async, background tasks.
license: MIT
---

# Django Expert

The outcome is code that fits the installed Django and DRF versions, with migrations that have been read and tests that pass.

If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green order: the failing test for a unit comes before its implementation.

## Support

5.2 is the LTS, supported until April 2028. 4.2 support ended in April 2026 and 5.1 in December 2025. 6.0 and 6.1 need Python 3.12 or later.

## 6.0

- `DEFAULT_AUTO_FIELD` defaults to `BigAutoField`. A project that relied on the old default must set it, or new migrations will change primary keys.
- Built-in CSP: `ContentSecurityPolicyMiddleware` and `SECURE_CSP`.
- Built-in tasks (`@task`, `.enqueue()`) come with no worker. The default `ImmediateBackend` runs the task at once, inside the caller: production needs a real backend and worker.

## 6.1

- `QuerySet.fetch_mode()`: `FETCH_PEERS` loads a missing field for the whole result set at once; `FETCH_RAISE` raises instead of querying, which catches N+1 in tests.
- Needs PostgreSQL 15, MariaDB 10.11 or MySQL 8.4 or later.
- The `EMAIL_*` settings and `get_connection()` are deprecated in favour of `MAILERS`.

## DRF 3.18

- Drops Django 4.2 to 5.1.
- `many=True` serializer errors are a dict, not a list. Clients and tests that index the list break.

## Traps

- Transactions do not work in async code: put the transactional part in one sync function and call it with `sync_to_async`.
- `queryset.update()` and `bulk_create()` skip `save()` and the save signals.
