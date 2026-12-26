---
name: python-pro
description: Use when writing, typing, testing or packaging Python — type hints, asyncio, pytest, mypy, uv, Python version upgrades.
license: MIT
---

# Python Pro

The outcome is code that fits the project's `requires-python` and passes its tests, linter and type checker.

If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green order: the failing test for a unit comes before its implementation.

## House rules

- New projects use `uv` (`uv add`, `uv run`, a committed `uv.lock`, dev tools in `[dependency-groups]`). Keep Poetry or pip-tools where the project already has them.
- Type every signature. Check with the project's checker; for new code, `mypy --strict`.
- Format and lint with what the project has (`ruff`, `black`).

## Version facts

- 3.10 reached end of life in October 2026. 3.11 is supported until October 2027. New projects target 3.12 or later; 3.11 is the floor for existing ones.
- 3.14: annotations are evaluated lazily (read them through `annotationlib`); `asyncio.get_event_loop()` raises `RuntimeError` with no current loop; `multiprocessing` starts with `forkserver`, not `fork`, on Linux; free-threaded builds are officially supported; template strings (`t"..."`).
- 3.14 deprecates `asyncio.iscoroutinefunction` and the event loop policy system, both to be removed in 3.16.
- 3.15: UTF-8 is the default encoding; `lazy import`; `frozendict` and `sentinel` built-ins.
- mypy 2.0 turned on `--local-partial-types` and `--strict-bytes`.
- pytest-asyncio 1.0 removed the `event_loop` fixture: use `loop_scope`.
