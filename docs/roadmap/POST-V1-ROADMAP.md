# WON Post-v1.0 Desirability & Adoption Roadmap (`v1.1` → `v2.0`)

> **Status**: `ACTIVE` (`v1.0.0-selfhosted` through `v2.0` ALL `IMPLEMENTED`)
> **Date**: 2026-12-14
> **Parent Blueprint**: [Roadmap Overview](../roadmap.md)

## Strategic Objective

With **v1.0.0-selfhosted**, WON achieved its hardest compiler engineering milestone early: a **100% Go-free, self-hosted compiler** (`bootstrap/seed/wonc.won.c` → Stage 2 == Stage 3 bit-identical C11), ownership/NLL checking, LIFO `Drop`, Zero-GIL concurrency, OS sandboxing, and zero-IPC embedded CPython.

This roadmap focuses on the **developer desirability layer** — closing the gap between a working compiler foundation and a language developers actively choose over Python, Go, and Rust:

> **Python's readability + Rust's speed & compile-time safety (without lifetime gymnastics) + Go's one-tool/one-binary simplicity + effortless C & Python interop + first-class AI-agent ergonomics.**

Every release preserves the non-negotiable Go-free self-hosted bootstrap convergence invariant and zero ASan/UBSan/TSan regressions.

## Release Overview

| Release | Theme | Core Promise Unlocked | Status |
|---|---|---|---|
| **v1.0.0** | Self-Hosted & Go-Free Core | Independent compiler, ownership/NLL, Drop, Zero-GIL sync, OS sandbox, zero-IPC CPython | `IMPLEMENTED` |
| **v1.1** | Developer Joy & Ergonomics | Writing WON feels like Python, not C (`String`, `f"{x}"`, polymorphic `print`/`println`, `..`/`..=` ranges, `not`, `_` discards, `Option`/`Result` helpers) | `IMPLEMENTED` |
| **v1.2** | Real Generics & Auto-Memory | Monomorphized `Vec[T]`, `HashMap[K, V]`, `Mutex[T]`, `Channel[T]`, `Shared[T]`/`Arc[T]` with automatic LIFO `Drop`, closures, and `scope s:` / `s.spawn:` | `IMPLEMENTED` |
| **v1.3** | Batteries-Included Stdlib & C Interop | Real `std::json`, `std::net::http`, `std::time`, `std::rand`, `std::fs`, C Interop Stage 2 + official **SQLite** & **libcurl** bindings | `IMPLEMENTED` |
| **v1.4** | Native `won` CLI, Live `won query` & AI Loop | Single native `won` binary, live TIR semantic queries for LSP/AI agents, rich caret diagnostics | `IMPLEMENTED` |
| **v1.5** | Public Proof & Multi-Platform | Public Rust/Zig/C++/Go/Python benchmark suite, Linux `aarch64` + Windows, 3 flagship showcase apps | `IMPLEMENTED` |
| **v2.0** | Ecosystem & WON Bridge | Package manager (`won add` + lockfile), `.pyi`/Arrow Python interop, first native C++/Rust adapters | `IMPLEMENTED` |

## v1.1 — Developer Joy & Ergonomics

**Goal**: Make everyday WON code concise, readable, and free of C-style boilerplate.

- **Owned `String` (`std::strings::string`)**: Heap-owned UTF-8 `String` with `impl Drop`, `.as_str()`, `string_from`, `string_from_i64/f64/bool`, `push_str`, `push_i64`, `concat`, `trim`, `contains`, `starts_with`, `ends_with`, `eq_str`, and `parse_i64`.
- **Zero-allocation f-strings & polymorphic `print`/`println`**: `f"Hello, {name}! sum={total}"` and `print(x)` / `println(x)` working natively across `&str`, integers, floats, and `bool` via C11 `_Generic`.
- **Syntax & ergonomics**:
  - `for i in a..b:` (exclusive) and `for i in a..=b:` (inclusive) range loops.
  - `not` boolean keyword alongside `!`.
  - Reusable `let _ = ...` discard bindings without C11 symbol collisions.
  - Ergonomic `Option`/`Result` methods: `.is_some()`, `.is_none()`, `.is_ok()`, `.is_err()`, `.unwrap_or(default)`.
- **Input & CLI basics**: `std::io::stdio::read_line()` and `std::env::env_arg(idx)`.

**Exit Gate**: Master Plan §4-style code compiles and runs natively; new `tests/golden/v1_1_ergonomics` passes in native + ASan+UBSan; Stage 2 == Stage 3 bit-identical C11; all 8/8 Go-free verification gates pass.

## v1.2 — Real Generics & Zero-Boilerplate Memory (`IMPLEMENTED`)

**Goal**: Eliminate manual `*_free()` calls and concrete-type duplication while keeping compile-time safety without lifetime annotations.

- Monomorphization in TIR → C11 for generic structs, enums, functions, and `impl[T]` methods.
- Generic `Vec[T]`, `HashMap[K, V]`, `Mutex[T]`, and `Channel[T]` with automatic LIFO `Drop`.
- Escape-hatch shared ownership: `Shared[T]` and `Arc[T]`.
- Closures and structured `scope:` / `spawn` syntax.

**Exit Gate**: A multi-threaded in-memory key-value store written in safe WON (0 `unsafe`, 0 manual `free`) passes ASan (0 leaks) and TSan (0 races).

## v1.3 — Batteries-Included Stdlib & Flagship C Libraries (`IMPLEMENTED`)

**Goal**: Enable real CLI tools, HTTP/JSON services, and SQLite apps without raw C wrappers.

- Full `std::json` parser and serializer (`JsonValue` + `Result` errors).
- Full `std::net` (DNS, host/IP TCP client & server) and zero-dependency `std::net::http` (HTTP/1.1).
- `std::time`, `std::rand`, and expanded `std::fs`.
- C Interop Stage 2 (callbacks, opaque handles, variadics) + official `bindings/sqlite` and `bindings/libcurl`.

**Exit Gate**: End-to-end concurrent HTTP + SQLite JSON API server and HTTPS client pass integration tests in CI.

## v1.4 — Native `won` CLI, Live `won query` & AI Superpowers (`IMPLEMENTED`)

**Goal**: Deliver the "One tool. One file. Built for AI agents." promise with zero Python dependency for the toolchain.

- Port `tools/won_cli/` into native WON (single standalone `won` binary).
- Live TIR/symbol-table `won query` (`type-at`, `symbol-def`, `references`, `call-graph`, `ownership-state`, `ffi-contracts`, `capabilities`) powering both LSP and AI agents.
- Multi-line caret diagnostics with ownership traces and `won fix`.
- Versioned, CI-tested AI Guide (`ai/guide/`).

**Exit Gate**: `won` runs cleanly without Python or Go installed; automated AI-repair suite verifies end-to-end diagnose → fix → verify loop.

## v1.5 — Public Proof, Benchmarks & Multi-Platform Launch (`IMPLEMENTED`)

**Goal**: Independently verifiable performance and cross-platform reach prior to public launch.

- Public 7-language benchmark suite (**WON, C, C++, Rust, Zig, Go, Python**) covering JSON, HTTP, SQLite, concurrency, FFI, startup, binary size, and compile times.
- Linux `aarch64` and Windows (`x86_64`) CI targets + Windows sandbox design.
- One-line installer (`< 30s` install-to-binary) and static dependency auditing (`won build --static`).
- 3 flagship showcase apps (HTTP+SQLite API, sandboxed AI tool runner, WON + zero-copy NumPy pipeline).

**Exit Gate**: Reproducible 7-language benchmark report published; green CI across Linux (`x86_64`, `aarch64`), macOS (`arm64`, `x86_64`), and Windows.

## v2.0 — Package Ecosystem & WON Bridge (`IMPLEMENTED`)

**Goal**: Scale into a polyglot native ecosystem.

- Package manager (`won.toml` + `won.lock` + `won add`) with per-package capability declarations.
- Embedded Python v2 (`.pyi` stub ingestion, Apache Arrow C Data Interface zero-copy exchange, optional worker isolation).
- WON Bridge v1 (`bridge/`): adapter manifest + conformance suite + first native C++/Rust library adapters.
- Evidence-gated backend evaluation (QBE/LLVM only if profiling proves C11 is a bottleneck).

**Exit Gate**: External project uses `won add` with a native C/Rust adapter, inspects compile-time capabilities, and builds cleanly.
