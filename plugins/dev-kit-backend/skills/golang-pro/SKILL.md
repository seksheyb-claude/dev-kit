---
name: golang-pro
description: Use when writing, debugging or profiling Go — concurrency, generics, gRPC, CLIs, benchmarks, Go version upgrades.
license: MIT
---

# Golang Pro

The outcome is code that fits the `go` directive in `go.mod` and passes `go vet ./...`, `go test -race ./...` and the project's linter.

If this project's constitution (`docs/global/project/constitution.md`) declares a Test-First/TDD principle, load `dev-kit-core:testing` and follow its red-green order: the failing test for a unit comes before its implementation.

## Version facts

Go supports the two newest major releases: 1.26 and 1.27 at the end of 2026.

- 1.24: `testing.B.Loop` for benchmarks; `tool` directives in `go.mod` replace `tools.go`.
- 1.25: `GOMAXPROCS` follows the container's CPU limit, so `automaxprocs` and manual settings are unneeded; `testing/synctest` for concurrent tests without sleeps; `sync.WaitGroup.Go`.
- 1.26: `new(expr)` returns a pointer to a value; `errors.AsType[T]`; `go fix` applies modernisers; the Green Tea garbage collector is the default; `go mod init` writes the previous minor version.
- 1.27: methods may declare type parameters (interface methods may not, and generic methods cannot satisfy interfaces); `encoding/json/v2` is in the standard library; a `goroutineleak` profile; the `asynctimerchan` GODEBUG setting is gone.
- 1.27 also runs `encoding/json` on the v2 engine: behaviour is kept, error message text may differ, so tests must not match it.

`encoding/json/v2` is stricter than v1 (it rejects invalid UTF-8 and duplicate object names). Moving a caller to it is a behaviour change.

## Traps

- `grpc.NewClient` resolves targets with `dns` by default; `grpc.Dial` used `passthrough`. Custom dialers (such as `bufconn` tests) need `passthrough:` in the target.
