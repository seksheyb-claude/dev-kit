---
name: rust-engineer
description: Use when writing, reviewing or debugging Rust — ownership and lifetimes, traits, async with tokio, unsafe and FFI, Cargo, edition upgrades.
license: MIT
---

# Rust Engineer

The outcome is code that fits the crate's edition and `rust-version` and passes `cargo fmt --check`, `cargo clippy --all-targets --all-features` and `cargo test`.

## Edition 2024 (Rust 1.85)

Upgrade with `cargo fix --edition`, then review: it cannot judge behaviour.

- Temporaries in `if let` scrutinees and block tail expressions drop earlier, which changes when locks and `RefCell` borrows are released.
- Return-position `impl Trait` captures every lifetime in scope; narrow it with `use<..>`.
- `std::env::set_var` and `remove_var` are `unsafe`; `extern` blocks are `unsafe extern`; taking a reference to a `static mut` is denied by lint.
- The default resolver (3) takes `rust-version` into account.

Newer syntax raises the minimum version: async closures 1.85, `let` chains 1.88 (edition 2024 only), `if let` guards on match arms 1.95.

## Traps

- `async fn` in a trait is not `dyn`-compatible, and its future carries no `Send` bound the caller can rely on. Declare `-> impl Future<Output = T> + Send`, or use `async-trait` where `dyn` is needed.
- `tokio::select!` drops the losing futures. Check that each branch is cancel-safe, or data is lost.
- Do not hold a `std::sync` lock guard across `.await`.
- CPU-bound or blocking work does not belong on `tokio::spawn`: use `spawn_blocking` or a `rayon` pool.

## House rules

- `thiserror` for library errors; `anyhow` is for applications.
- Each `unsafe` block states the invariant that makes it sound. Run Miri on unsafe code where the dependencies allow it.
