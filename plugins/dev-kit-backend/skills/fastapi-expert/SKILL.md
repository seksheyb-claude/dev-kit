---
name: fastapi-expert
description: Use when building, testing or upgrading a FastAPI service — Pydantic v2 models, dependencies, async SQLAlchemy, JWT auth, migration from Django.
license: MIT
---

# FastAPI Expert

The outcome is an API that fits the installed FastAPI, Pydantic and SQLAlchemy versions, with its status codes and OpenAPI schema checked by tests.

If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green order: the failing test for a unit comes before its implementation.

FastAPI releases often and breaks behaviour in minor versions, so read the [release notes](https://fastapi.tiangolo.com/release-notes/) between the pinned and target version.

## FastAPI changes

- 0.128 dropped `pydantic.v1`; 0.129 dropped Python 3.9 and 0.162.6 dropped 3.10.
- 0.132: a JSON request without a valid JSON `Content-Type` is rejected. `strict_content_type=False` restores the old behaviour.
- 0.137: `router.routes` is a tree, not a flat list of `APIRoute`. Code that walks or edits it misses routes.
- 0.146 to 0.162 changed how omitted and empty query and form values are parsed, including booleans and file inputs. Test form endpoints after an upgrade.
- The exit code of a `yield` dependency runs after the response is sent. Background tasks must open their own resources.

## Libraries

- Use PyJWT and `pwdlib` (Argon2) for new auth code, as the FastAPI docs do. Keep `passlib` only to read legacy hashes.
- SQLAlchemy 2.1 installs `greenlet` only with `sqlalchemy[asyncio]`, and a plain `postgresql://` URL now means psycopg 3, not psycopg2.

## Traps

- A blocking call in `async def` stalls every request. Use a plain `def` endpoint or an async library.
- Set `expire_on_commit=False` on `async_sessionmaker`, or reading an attribute after commit fails.
- httpx 0.28 removed `AsyncClient(app=...)`: pass `transport=ASGITransport(app=app)`. It does not run lifespan; wrap the app in `LifespanManager` when the test needs it.

## Migrating from Django

Move one route group at a time behind a proxy, both sharing the database. Keep Django as the owner of the schema until the last writer has moved, and check that existing password hashes still verify.
