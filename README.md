<div align="center">

<img src="docs/assets/won-logo.svg" alt="WON Programming Language Logo" width="260" />

<br />

**Pythonic clarity. C-class native speed. Zero garbage collector. Zero GIL. Zero-IPC embedded Python.**

[![Version](https://img.shields.io/badge/version-v3.0.0--selfhosted-51B57F?style=for-the-badge)](docs/phase-5/v1.0-release-notes.md)
[![Edition](https://img.shields.io/badge/edition-2026-0A0F0D?style=for-the-badge)](docs/phase-5/v1.0-stability-guarantee.md)
[![Bootstrap](https://img.shields.io/badge/bootstrap-100%25%20Go--Free%20C11%20Seed-10b981?style=for-the-badge)](docs/self-hosting/GO-RETIREMENT-RECORD.md)
[![Safety](https://img.shields.io/badge/safety-ASan%2BUBSan%20%7C%20TSan%200%20Races-f59e0b?style=for-the-badge)](docs/phase-4/acceptance-report.md)
[![Docs](https://img.shields.io/badge/docs-kitilab.github.io%2FWON-3A9464?style=for-the-badge)](https://kitilab.github.io/WON/)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MIT-64748b?style=for-the-badge)](LICENSE)

[Quickstart](#quickstart) • [What's New in v3.0](#whats-new-in-v30) • [Architecture](#architecture) • [Benchmarks](#verified-benchmarks) • [Embedded Python](#zero-ipc-embedded-python) • [Docs Site](https://kitilab.github.io/WON/) • [Documentation](#documentation)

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

## What's New in v3.0 (Phase 7 Complete)

- **Multi-Backend Native Compiler (`--backend=c11 | llvm | qbe`)**:
  - **Direct LLVM IR Backend (`--backend=llvm`, `--emit-llvm`)**: Pure-WON emitter (`compiler/wonc/codegen/llvm.won`) emits textual LLVM IR directly from verified TIR with borrow-checker `noalias` / `readonly` pointer attributes, `nsw` integer arithmetic, multi-target triples, and `!won.line` source metadata—zero C++ LLVM SDK bloat.
  - **Fast QBE IL Backend (`--backend=qbe`, `--emit-qbe`)**: Lightweight QBE SSA emitter (`compiler/wonc/codegen/qbe.won`) for ultra-fast dev compiles alongside portable C11.
- **Hardware-Accelerated SIMD Tensor Kernels (`std::math::tensor`)**:
  - Upgraded `dot_f64` and `cosine_sim_f64` and added `dot_f32`, `axpy_f64`, and cache-friendly `matmul_f64` backed by x86_64 AVX2/FMA, Apple Silicon ARM64 NEON, and 4× unrolled scalar paths.
- **Zero-Server Sparse Package Registry & Editor LSP v3.0**:
  - **`won publish`, `won add <pkg>@^1.0 --registry=...`, `won update`**: Cargo-style sparse JSON index with SemVer resolution and FIPS 180-4 SHA-256 lockfile pinning ([`docs/registry.md`](docs/registry.md)).
  - **Upgraded Native `won lsp` + VS Code Extension (`editors/vscode/`)**: Added `textDocument/definition`, `textDocument/completion`, and `textDocument/codeAction` alongside a TextMate grammar and language configuration.

### Previous Release (`v2.6`)

- **Payload-Enum `match`, Exhaustiveness & `.unwrap()`**:
  - **Full `match` Lowering for `Option`, `Result` & Custom Payload Enums**: `match` expressions and statements now lower `Option::Some(v)` / `Option::None`, `Result::Ok(v)` / `Result::Err(e)`, and user payload enums (`Shape::Circle(r)`, etc.) cleanly to C11 `if/else if` tag dispatch with typed payload bindings, inline statement arms (`return`/`break`/`continue`), and indented multi-statement arm blocks.
  - **Exhaustiveness & Variant Payload Checking**: Enforces `WON-MAT-001` exhaustiveness on builtin `Option`/`Result` matches, rejects unknown variants (`WON-ADT-001`), and checks variant payload arity & types (`WON-TYP-001`).
  - **`.unwrap()` Built-in Method**: `Option[T].unwrap()` and `Result[T, E].unwrap()` lower to panic-on-empty runtime helpers alongside `.unwrap_or(default)`.
- **Compiler Soundness & Ownership Hardening**:
  - **Generic Body Ownership & Trait Bounds**: CFG/borrow analysis now runs inside generic function bodies (catching use-after-move `WON-MEM-001` inside `[T]` functions), and call sites enforce `[T: Trait]` bounds (`WON-TRT-003`).
  - **Shared-Reference Mutation, Recursive Structs & Indexing Guards**: Blocks mutation through `&T` (`s.x = v` and `*r = v`, `WON-MUT-002`), rejects infinite-size value-recursive structs (`WON-TYP-005`), rejects undefined function calls (`WON-NAM-001`) and invalid indexing such as `Vec[i64][0]` (`WON-TYP-002`), allows borrowing unmoved sibling fields after partial moves (`&(p.b)`), and eliminates dead `Drop` calls after `return`/`break`/`continue`.
- **AI-Agent CLI & Fair Benchmark Overhaul**:
  - **Full `diagnostics[]` JSON Array & Richer `won explain`**: `wonc check --format=json` emits every error with `code`, `message`, `line`, `col`, and `hint` (with zero spurious secondary `WON-INT-001` errors); `wonc --help`, binary-relative `std/` discovery, bare `won query` symbol listing, and 20+ `won explain` codes.
  - **Fair, Apples-to-Apples Benchmarks**: Replaced C-intrinsic `array_sum_2m` with pure-WON `Vec[i64]`, added pure-WON `HashMap[i64, i64]` (`hashmap_100k`), equalized `-O3` + symbol stripping across all compiled languages, and added equal-thread `-O3 -march=native -pthread` C11 baselines to the HPC suite.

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
    let msg = f"Hello from WON v2.6! fib(10)={clamped}"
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
2. **28/28** golden test suites in both native and ASan+UBSan modes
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

All numbers below are measured on `Linux x86_64` (15 trials median, equal `-O3` + symbol stripping across all compiled languages, pure-WON `Vec[i64]` & `HashMap[i64, i64]` loops with zero C-intrinsic shortcuts) and are reproducible with `python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15`.

<p align="center">
  <img src="docs/assets/won-benchmarks.svg" alt="WON v2.6 Fair Benchmarks — WON vs C vs C++ vs Rust vs Python" width="100%" />
</p>

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (`--release`)** | **1.147** | **4.980** | **6.219** | **6.063** | **0.415** | **124.5** | **14,512** |
| **C (C11 `-O3 -s`)** | 1.127 | 4.989 | 6.257 | 5.446 | 0.433 | 86.0 | 14,504 |
| **C++17 (`-O3 -s`)** | 1.114 | 4.982 | 12.826 | 4.794 | 0.408 | 471.9 | 18,792 |
| **Rust (`-C opt-level=3 -C strip=symbols`)** | 1.798 | 4.985 | 6.931 | 5.175 | 0.596 | 240.8 | 355,768 |
| **Python 3** | 67.941 | 297.375 | 89.225 | 14.305 | 9.246 | — | — |

> Full report & JSON data: [`benchmarks/v1_5_suite/REPORT.md`](benchmarks/v1_5_suite/REPORT.md) • Fair multi-core HPC suite (`--native` vs equal-thread `-O3 -march=native -pthread` C11): [`benchmarks/v2_1_hpc/run_hpc_bench.py`](benchmarks/v2_1_hpc/run_hpc_bench.py) • Historical v1.0 archive: [`docs/performance/V1.0-BENCHMARKS.md`](docs/performance/V1.0-BENCHMARKS.md)

## Standard Library (`std/`)

| Module | Capabilities |
|---|---|
| `std::core` | `memory` (allocator primitives), `math` (`min`, `max`, `clamp`, `abs`, `gcd`, `pow`, `popcount`) |
| `std::math` | `tensor` (AVX2/NEON SIMD `dot_f64`, `dot_f32`, `cosine_sim_f64`, `axpy_f64`, `matmul_f64`, `bf16`/`f16`) |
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
| v2.0–v2.6 | **Security Hardening, Tagged Unions, Payload-Enum `match`, Generic Ownership/Trait Bounds, AI CLI & Fair Benchmarks** | `IMPLEMENTED` | [`std/README.md`](std/README.md) |
| Phase 7 | **Direct LLVM/QBE Backends, SIMD Tensors, Sparse Package Registry & LSP v3.0** | `IMPLEMENTED` | [`docs/registry.md`](docs/registry.md) |

## Documentation

- **Live Docs Site**: [`https://kitilab.github.io/WON/`](https://kitilab.github.io/WON/)
- **Architecture & Vision**: [`docs/vision.md`](docs/vision.md) • [`docs/compiler-architecture.md`](docs/compiler-architecture.md) • [`docs/memory-model.md`](docs/memory-model.md) • [`docs/security-model.md`](docs/security-model.md)
- **Language Specification**: [`docs/language-spec/README.md`](docs/language-spec/README.md)
- **Standard Library Reference**: [`std/README.md`](std/README.md)
- **Bootstrap & Go Retirement**: [`bootstrap/seed/README.md`](bootstrap/seed/README.md) • [`docs/self-hosting/GO-RETIREMENT-RECORD.md`](docs/self-hosting/GO-RETIREMENT-RECORD.md)
- **Architecture Decision Records**: [`docs/decisions/ADR-001-c-codegen-backend.md`](docs/decisions/ADR-001-c-codegen-backend.md) through [`ADR-012`](docs/decisions/ADR-012-native-string-aggregate-layout-and-allocator.md)
- **Contributing & Governance**: [`CONTRIBUTING.md`](CONTRIBUTING.md) • [`GOVERNANCE.md`](GOVERNANCE.md) • [`SECURITY.md`](SECURITY.md) • [`AGENTS.md`](AGENTS.md)
