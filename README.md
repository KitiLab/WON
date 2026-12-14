<div align="center">

<!-- LOGO_SLOT: Insert custom WON logo SVG/PNG here once finalized
<img src="docs/assets/won-logo.svg" alt="WON Language Logo" width="180" />
-->

# WON

**Pythonic clarity. C-class native speed. Zero garbage collector. Zero GIL. Zero-IPC embedded Python.**

[![Version](https://img.shields.io/badge/version-v2.4.0--selfhosted-0ea5e9?style=for-the-badge)](docs/phase-5/v1.0-release-notes.md)
[![Edition](https://img.shields.io/badge/edition-2026-6366f1?style=for-the-badge)](docs/phase-5/v1.0-stability-guarantee.md)
[![Bootstrap](https://img.shields.io/badge/bootstrap-100%25%20Go--Free%20C11%20Seed-10b981?style=for-the-badge)](docs/self-hosting/GO-RETIREMENT-RECORD.md)
[![Safety](https://img.shields.io/badge/safety-ASan%2BUBSan%20%7C%20TSan%200%20Races-f59e0b?style=for-the-badge)](docs/phase-4/acceptance-report.md)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MIT-64748b?style=for-the-badge)](LICENSE)

[Quickstart](#quickstart) • [What's New in v2.4](#whats-new-in-v24) • [Architecture](#architecture) • [Benchmarks](#verified-benchmarks) • [Embedded Python](#zero-ipc-embedded-python) • [Documentation](#documentation)

</div>

---

## Why WON?

WON is a **self-hosted, natively compiled systems programming language** designed for developers and AI coding agents that want Python-level readability without paying interpreter, GC, or GIL overhead.

- **C-Class Native Performance**: Compiles through a verified Typed IR (TIR) to portable LP64 C11 (`GCC` / `Apple Clang -O3` / `--lto`), producing tiny standalone binaries (~14.5 KB stripped) with zero GC pauses and cross-target driver support (`linux-x86_64-gnu`, `linux-arm64-gnu`, `macos-arm64`, `macos-x86_64`, `windows-x86_64`, `wasm32-wasi`).
- **Nanosecond Runtime & AI Primitives**: Built-in O(1) bump `Arena` allocator (`std::mem::arena`), lock-free cache-line-aligned C11 atomic `SpscI64` ring buffer (`std::sync::spsc`), IEEE-754 `bf16`/`f16` + `dot_f64`/`cosine_sim_f64` (`std::math::tensor`), and non-blocking POSIX `poll(2)` event loop (`std::net::poller`).
- **Compile-Time Ownership & Security Hardening**: Affine moves, cross-block NLL borrow checking (`WON-MEM-003` / `WON-MEM-006`), deterministic `Drop` elaboration (including `break`/`continue` loop unwinding), `WON-MOD-002` import path-traversal guards, `WON-SEC-001` capability + `won.lock` SHA-256 integrity auditing, and `--hardened` builds.
- **True Zero-GIL Concurrency**: Structured `pthread` scoped parallelism (`std::sync::Scope`), `AtomicI64`, `Mutex[T].with_lock` (with nested `if`/`for`/`while` control flow), bounded `ChanI64`, and lock-free `SpscI64` verified with ThreadSanitizer (0 data races).
- **Zero-IPC Embedded CPython, Arrow & DLPack v1.0**: Embed CPython directly inside native WON binaries (`std::python::cpython`) with `pthread_once` + GIL synchronization, and share tensors/buffers with Python, NumPy, PyTorch, and JAX via `PyMemoryView_FromMemory`, Apache Arrow C Data Interface (`std::python::arrow`), and DLPack v1.0 (`std::python::dlpack`).
- **100% Self-Hosted (Go Retired)**: Bootstraps cold from a single plain-text C11 seed ([`bootstrap/seed/wonc.won.c`](bootstrap/seed/wonc.won.c)) with zero checked-in binaries and zero Go dependency; Stage 2 and Stage 3 converge bit-for-bit.
- **AI-Native Zero-Python Toolchain**: Standalone native `won` CLI (`compiler/won/main.won`) with live `won query`, `won fix`, `won add` + SHA-256 `won.lock`, `won audit-caps`, `won test` auto-discovery, live `won lsp` (`publishDiagnostics`, `documentSymbol`, `hover`), JSON-RPC 2.0, and CI-tested [AI Guide](ai/guide/WON-AI-GUIDE-v1.4.md).
- **Polyglot Interop (WON Bridge v1)**: Call native C++17 & Rust libraries via [WON Bridge](bridge/README.md).

## What's New in v2.4

- **AI-Era & Platform Expansion**:
  - **DLPack v1.0 Zero-Copy Tensor Interop (`std::python::dlpack`, `std/runtime/won_dlpack_rt.h`)**: Export 1D `i64` / `bf16` tensors as standard DLPack v1.0 `DLManagedTensor` handles for PyTorch, JAX, and NumPy with zero serialization.
  - **AI Numeric Primitives (`std::math::tensor`)**: Portable IEEE-754 `bf16` and `f16` conversions (`f32_to_bf16`, `bf16_to_f32`, `f32_to_f16`, `f16_to_f32`) plus `dot_f64` and `cosine_sim_f64`.
  - **Non-Blocking Event-Loop Poller (`std::net::poller`)**: Portable POSIX `poll(2)` multiplexer (`Poller`, `poller_add`, `poller_wait`) with non-blocking pipe helpers.
  - **Expanded Cross-Targets**: Added `linux-arm64-gnu`, `windows-x86_64`, and `wasm32-wasi` to `wonc --target`.
- **Language, Borrow Checker & Supply-Chain Polish**:
  - **Nested Control Flow Inside Parenthesized Closures**: `if` / `for` / `while` blocks inside `Mutex.with_lock(|v|: ...)` now parse cleanly without `WON-SYN-004`.
  - **Cross-Block NLL Loan Propagation**: Borrow checker tracks carrier references across CFG blocks so mutating a borrowed place before a later-block read is reliably rejected (`WON-MEM-006`).
  - **Generic `Option[Struct]` Parity**: Qualified `Option::Some(struct_val)` and `Option::None` now lower directly to monomorphized `Option__<Struct>` C11 types.
  - **Lockfile Integrity Enforcement**: `won audit-caps` verifies 64-character lowercase hex `integrity_sha256` digests in `won.lock`.
- **End-to-End Showcase**: Run [`examples/v2_4_ai_pipeline/main.won`](examples/v2_4_ai_pipeline/main.won) for an end-to-end cosine retrieval, `bf16` quantization, DLPack export, `Mutex.with_lock`, non-blocking `Poller`, `Arena`, and SHA-256 pipeline.

## Architecture

<p align="center">
  <img src="docs/assets/won-architecture.svg" alt="WON Self-Hosted Compiler & Ecosystem Architecture" width="100%" />
</p>

## Quickstart

WON requires **only a standard C11 compiler (`clang` or `gcc`)** — zero Go toolchain, zero Python runtime dependency for `won`, zero LLVM download, and zero checked-in binaries.

### 1. One-Line Install (Prebuilt Binaries + SHA-256 Verification)

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
```

Downloads the verified prebuilt `wonc` + `won` + `std/` bundle for your OS/architecture (`linux-x86_64-gnu`, `linux-arm64-gnu`, `macos-x86_64`, `macos-arm64`) with `SHA256SUMS.txt` verification — and automatically falls back to cold C11 seed bootstrapping if no prebuilt binary exists for your platform.

<details>
<summary>Alternative: Cold Bootstrap from Source (~15 seconds)</summary>

```bash
git clone https://github.com/KitiLab/WON.git && cd WON
sh install.sh --verify
export PATH="$HOME/.won/bin:$PATH"
```

</details>

### 2. Write & Compile Your First Program

```python
// hello.won
import std::core::math

fn fib(n: i32) -> i32:
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)

fn main() -> i32:
    let clamped = math::clamp_i64(fib(10) as i64, 0 as i64, 100 as i64)
    let msg = f"Hello from WON v2.4! fib(10)={clamped}"
    println(msg)
    return 0
```

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
```

### 3. Run the Full 8-Gate Go-Free Verification Suite

```bash
bash tools/verify_all.sh
```

Verifies in one command:
1. Cold C11 seed bootstrap → Stage 2 == Stage 3 bit-identical C11 convergence
2. **25/25** golden test suites in both native and ASan+UBSan modes
3. Self-hosted compiler regression suite under ASan+UBSan
4. Unified `won` CLI, JSON diagnostics, AI interfaces, `won test`, and `won lsp` tests
5. Relative Markdown link integrity (0 broken links)
6. Phase 4 `WON-SEC-001` capability audit, `--hardened` build, ASan+UBSan frontend fuzzer, and TSan 0-race gate
7. Phase 5 / v1.5 standalone release bundle packaging & isolated off-repo build verification
8. Phase 6 embedded Python zero-copy example (`dlopen` + direct `<Python.h>`) & v2.0 ecosystem suite

## Zero-IPC Embedded Python

Embed CPython directly in-process and mutate WON heap arrays in place via CPython's Buffer Protocol (`PyMemoryView_FromMemory`) with zero serialization or copy overhead ([`examples/phase6_embedded_python/main.won`](examples/phase6_embedded_python/main.won)):

```python
import std::collections::vec
import std::python::cpython

fn main() -> i32:
    if cpython::init() == false:
        return 1

    var tensor = vec::i64buf_new()
    vec::i64buf_push(&mut tensor, 10 as i64)
    vec::i64buf_push(&mut tensor, 20 as i64)
    vec::i64buf_push(&mut tensor, 30 as i64)

    // Expose WON memory directly to Python (compatible with memoryview & np.frombuffer)
    let _b = cpython::bind_i64buf_zerocopy("won_tensor", &mut tensor, true)
    let _r = cpython::run("v = won_tensor.cast('q')\nfor i in range(len(v)): v[i] *= 2\n")
    let total = cpython::eval_i64("sum(v)", 0 as i64)

    let _c = cpython::run("del v, won_tensor")
    let _f = cpython::finalize()
    vec::i64buf_free(&mut tensor)
    return 0
```

## Verified Benchmarks

All numbers below follow [ADR-005](docs/decisions/ADR-005-public-benchmark-methodology.md) (5 warmup runs, 30 measured runs, median wall-clock time) and are reproducible with `python3 tools/bench_v1.py --wonc ./dist/bin/wonc`.

<p align="center">
  <img src="docs/assets/won-benchmarks.svg" alt="WON v1.0 vs C (-O3) vs Go Benchmarks" width="100%" />
</p>

| Benchmark | macOS WON (`--release`) | macOS C (`-O3`) | macOS Go `1.22` | Linux WON (`--release`) | Linux C (`-O3`) | Linux Go `1.22` |
|---|---:|---:|---:|---:|---:|---:|
| `fib_30` | **7.04 ms** | 7.37 ms | 11.16 ms | **1.65 ms** | 1.67 ms | 4.10 ms |
| `fnv1a_5m` | **10.68 ms** | 11.15 ms | 12.66 ms | **5.71 ms** | 5.62 ms | 6.30 ms |
| `array_sum_2m` | **18.09 ms** | 16.06 ms | 41.34 ms | **18.06 ms** | 7.13 ms | 50.56 ms |
| `hello_startup` | **4.71 ms** | 4.69 ms | 6.77 ms | **0.34 ms** | 0.33 ms | 0.97 ms |

> Full data and interactive dashboard: [`docs/performance/V1.0-BENCHMARKS.md`](docs/performance/V1.0-BENCHMARKS.md)

## Standard Library (`std/`)

| Module | Capabilities |
|---|---|
| `std::core` | `memory` (allocator primitives), `math` (`min`, `max`, `clamp`, `abs`, `gcd`, `pow`, `popcount`) |
| `std::math` | `tensor` (IEEE-754 `bf16`/`f16` conversions, `dot_f64`, `cosine_sim_f64`) |
| `std::mem` | `arena` (O(1) nanosecond bump allocator `Arena`, `arena_alloc`, `arena_reset`) |
| `std::crypto` | `sha256` (pure-WON FIPS 180-4 SHA-256 `sha256_hex`, `sha256_str`) |
| `std::io`, `std::fs` | `files`, `stdio`, `fs` (file/dir ops, secure temp paths) |
| `std::collections` | `vec` (`ByteBuf`, `I64Buf` with overflow guards), `hashmap` (`HashMapI64`) |
| `std::sync` | Zero-GIL `pthread` `Scope`, `AtomicI64`, `Mutex[T]`, `ChanI64`, lock-free `SpscI64` |
| `std::net` | `tcp` (loopback POSIX TCP listener & client), `poller` (non-blocking POSIX `poll(2)` event loop) |
| `std::python` | `cpython` (GIL-safe embedded CPython & `PyMemoryView`), `arrow` (Apache Arrow C Data Interface), `dlpack` (DLPack v1.0 zero-copy tensors) |
| `std::security` | `sandbox` (OS process hardening `PR_SET_NO_NEW_PRIVS` / `rlimit` / `umask`) |
| `std::strings`, `std::json`, `std::path`, `std::env`, `std::time`, `std::process`, `std::test` | `String`, UTF-8, FNV-1a, JSON helpers, paths, env, monotonic clock, `posix_spawnp`, assertions |

## Roadmap Status

| Phase | Milestone | Status | Report |
|---|---|---|---|
| Phase 0–1 | Foundation, Formal Grammar & Semantic Spec | `IMPLEMENTED` | [`docs/language-spec/README.md`](docs/language-spec/README.md) |
| Phase 2 | Ownership/NLL, Drop Elaboration, TIR & Self-Hosting | `IMPLEMENTED` | [`docs/self-hosting/GO-RETIREMENT-RECORD.md`](docs/self-hosting/GO-RETIREMENT-RECORD.md) |
| Phase 3 | Unified `won` CLI, JSON Diagnostics, AI Tooling & LSP | `IMPLEMENTED` | [`docs/phase-3/PHASE-3-FINAL-ACCEPTANCE.md`](docs/phase-3/PHASE-3-FINAL-ACCEPTANCE.md) |
| Phase 4 | Capability Audit (`WON-SEC-001`), `--hardened`, Fuzzing & TSan | `IMPLEMENTED` | [`docs/phase-4/acceptance-report.md`](docs/phase-4/acceptance-report.md) |
| Phase 5 | **WON v1.0.0 Public Release** (Edition `2026`, Packager, Benchmarks) | `IMPLEMENTED` | [`docs/phase-5/v1.0-release-notes.md`](docs/phase-5/v1.0-release-notes.md) |
| Phase 6 | **Embedded Python Integration** (Zero-IPC C-API & `PyMemoryView`) | `IMPLEMENTED` | [`docs/phase-6/acceptance-report.md`](docs/phase-6/acceptance-report.md) |
| v2.0–v2.4 | **Security Hardening, Tagged Unions, Arena/SPSC, DLPack v1.0, `bf16`/`f16`, Poller & Cross-Block NLL** | `IMPLEMENTED` | [`std/README.md`](std/README.md) |
| Phase 7 | Direct LLVM/QBE Backend & Online Package Registry | `PLANNED` | [`docs/roadmap.md`](docs/roadmap.md) |

## Documentation

- **Architecture & Vision**: [`docs/vision.md`](docs/vision.md) • [`docs/compiler-architecture.md`](docs/compiler-architecture.md) • [`docs/memory-model.md`](docs/memory-model.md) • [`docs/security-model.md`](docs/security-model.md)
- **Language Specification**: [`docs/language-spec/README.md`](docs/language-spec/README.md)
- **Standard Library Reference**: [`std/README.md`](std/README.md)
- **Bootstrap & Go Retirement**: [`bootstrap/seed/README.md`](bootstrap/seed/README.md) • [`docs/self-hosting/GO-RETIREMENT-RECORD.md`](docs/self-hosting/GO-RETIREMENT-RECORD.md)
- **Architecture Decision Records**: [`docs/decisions/ADR-001-c-codegen-backend.md`](docs/decisions/ADR-001-c-codegen-backend.md) through [`ADR-012`](docs/decisions/ADR-012-native-string-aggregate-layout-and-allocator.md)
- **Contributing & Governance**: [`CONTRIBUTING.md`](CONTRIBUTING.md) • [`GOVERNANCE.md`](GOVERNANCE.md) • [`SECURITY.md`](SECURITY.md) • [`AGENTS.md`](AGENTS.md)
