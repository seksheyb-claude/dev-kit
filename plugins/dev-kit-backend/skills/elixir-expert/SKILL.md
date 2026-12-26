---
name: elixir-expert
description: Use when the task involves Elixir or the BEAM ecosystem — Phoenix, LiveView, OTP, GenServer, supervision trees, Ecto, Mix, ExUnit, distributed/fault-tolerant systems, real-time features, concurrency, message passing, clustering.
---

# Elixir Expert

The outcome is code that fits the project's Elixir and OTP versions (`mix.exs`, `.tool-versions`) and its supervision tree, and passes `mix format --check-formatted`, `mix test` and, where the project uses it, `mix credo --strict`.

| Topic | Reference |
|---|---|
| GenServer, supervisors, Registry, Task, ETS | `references/otp-patterns.md` |
| Contexts, LiveView, streams, PubSub, Channels, forms | `references/phoenix-liveview.md` |

- Decide where a process sits in the supervision tree before writing it. Use a process only for state, concurrency or fault isolation.
- Return `{:ok, value}` or `{:error, reason}` for expected failures; let unexpected ones crash to the supervisor. Rescue only at boundaries.
- Elixir has a built-in type system since 1.17 that grows with each release; `@spec` and Dialyzer supplement it where the project already uses them.
- From Elixir 1.18 the standard library has `JSON`; keep Jason where the project already depends on it.
