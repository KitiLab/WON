<div align="center">

<!-- LOGO_SLOT: Insert custom WON logo SVG/PNG here once finalized
<img src="docs/assets/won-logo.svg" alt="WON Language Logo" width="180" />
-->

# WON

**Pythonic clarity. C-class native speed. Zero garbage collector. Zero GIL. Zero-IPC embedded Python.**

[![Version](https://img.shields.io/badge/version-v2.0.0--selfhosted-0ea5e9?style=for-the-badge)](docs/phase-5/v1.0-release-notes.md)
[![Edition](https://img.shields.io/badge/edition-2026-6366f1?style=for-the-badge)](docs/phase-5/v1.0-stability-guarantee.md)
[![Bootstrap](https://img.shields.io/badge/bootstrap-100%25%20Go--Free%20C11%20Seed-10b981?style=for-the-badge)](docs/self-hosting/GO-RETIREMENT-RECORD.md)
[![Safety](https://img.shields.io/badge/safety-ASan%2BUBSan%20%7C%20TSan%200%20Races-f59e0b?style=for-the-badge)](docs/phase-4/acceptance-report.md)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MIT-64748b?style=for-the-badge)](LICENSE)

[Quickstart](#quickstart) • [Architecture](#architecture) • [Benchmarks](#verified-benchmarks) • [Embedded Python](#zero-ipc-embedded-python) • [Documentation](#documentation)

</div>

---

## Why WON?

WON is a **self-hosted, natively compiled systems programming language** designed for teams and AI coding agents that want Python-level readability without paying interpreter, GC, or GIL overhead.

- **C-Class Native Performance**: Compiles through a verified Typed IR (TIR) to portable LP64 C11 (`GCC` / `Apple Clang -O3`), producing tiny standalone binaries (~14.5 KB stripped) with zero GC pauses.
- **Compile-Time Ownership & Safety**: Non-lexical lifetimes (NLL), affine moves, deterministic `Drop` elaboration, compile-time capability auditing (`WON-SEC-001`), and `--hardened` security builds.
- **True Zero-GIL Concurrency**: Structured `pthread` scoped parallelism (`std::sync::Scope`), lock-free `AtomicI64`, `MutexI64`, and bounded `ChanI64` verified with ThreadSanitizer (0 data races).
- **Zero-IPC Embedded CPython**: Embed CPython directly inside native WON binaries (`std::python::cpython`) and share `vec::I64Buf` / `f64` buffers with Python, NumPy, and PyTorch via `PyMemoryView_FromMemory` with zero serialization copy overhead.
- **100% Self-Hosted (Go Retired)**: Bootstraps cold from a single plain-text C11 seed ([`bootstrap/seed/wonc.won.c`](bootstrap/seed/wonc.won.c)) with zero checked-in binaries and zero Go dependency; Stage 2 and Stage 3 converge bit-for-bit.
- **AI-Native Zero-Python Toolchain**: Standalone native `won` CLI (`compiler/won/main.won`) with live `won query`, `won fix`, `won add` + `won.lock`, `won audit-caps`, JSON-RPC 2.0, LSP, and CI-tested [AI Guide](ai/guide/WON-AI-GUIDE-v1.4.md).
- **Polyglot Interop (WON Bridge v1 & Arrow)**: Call native C++17 & Rust libraries via [WON Bridge](bridge/README.md) and exchange zero-copy columnar buffers via Apache Arrow C Data Interface (`std::python::arrow`).

## Architecture

<p align="center">
  <img src="docs/assets/won-architecture.svg" alt="WON v2.0 Self-Hosted Compiler & Ecosystem Architecture" width="100%" />
</p>

## Quickstart

WON requires **only a standard C11 compiler (`clang` or `gcc`)** — zero Go toolchain, zero Python runtime dependency for `won`, zero LLVM download, and zero checked-in binaries. Install in ~15 seconds with `sh install.sh --verify`.

### 1. Cold Bootstrap & Install (`wonc`)

```bash
# Clone the repository
git clone https://github.com/KitiLab/WON.git && cd WON

# Bootstrap wonc from the plain-text C11 seed (macOS: omit -ldl)
cc -std=c11 -O2 -Istd/runtime bootstrap/seed/wonc.won.c -o /tmp/wonc_seed -pthread -ldl
/tmp/wonc_seed build --release -o /tmp/wonc compiler/wonc/main.won

# Package a standalone distribution under ./dist/bin/wonc
python3 tools/package_release.py --wonc /tmp/wonc --out-dir ./dist --verify
export PATH="$PWD/dist/bin:$PATH"
```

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
    if clamped == (55 as i64):
        println("Hello from WON v1.0!")
        return 0
    return 1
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
2. **18/18** golden test suites (210 assertions) in both native and ASan+UBSan modes
3. Self-hosted compiler regression suite under ASan+UBSan
4. Unified `won` CLI, JSON diagnostics, AI interfaces, and LSP tests
5. Relative Markdown link integrity (0 broken links)
6. Phase 4 `WON-SEC-001` capability audit, `--hardened` build, ASan+UBSan frontend fuzzer, and TSan 0-race gate
7. Phase 5 v1.0.0 standalone release bundle packaging & isolated off-repo build verification
8. Phase 6 embedded Python zero-copy example (in-process `dlopen` + direct `<Python.h>`)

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
| `std::io` | `files` (read/write/exists/mkdir_p), `stdio` (stdout writers) |
| `std::collections` | `vec` (`ByteBuf`, `I64Buf`), `hashmap` (`HashMapI64`) |
| `std::sync` | Zero-GIL `pthread` `Scope`, `AtomicI64`, `MutexI64`, bounded `ChanI64` |
| `std::net` | `tcp` (loopback POSIX TCP listener & client) |
| `std::python` | `cpython` (zero-IPC embedded CPython, primitive ↔ `PyObject*`, zero-copy `PyMemoryView`) |
| `std::security` | `sandbox` (OS process hardening `PR_SET_NO_NEW_PRIVS` / `rlimit` / `umask`) |
| `std::strings`, `std::json`, `std::path`, `std::env`, `std::process`, `std::test` | UTF-8 & FNV-1a, JSON helpers, path manipulation, env/process execution, assertions |

## Roadmap Status

| Phase | Milestone | Status | Report |
|---|---|---|---|
| Phase 0–1 | Foundation, Formal Grammar & Semantic Spec | `IMPLEMENTED` | [`docs/language-spec/README.md`](docs/language-spec/README.md) |
| Phase 2 | Ownership/NLL, Drop Elaboration, TIR & Self-Hosting | `IMPLEMENTED` | [`docs/self-hosting/GO-RETIREMENT-RECORD.md`](docs/self-hosting/GO-RETIREMENT-RECORD.md) |
| Phase 3 | Unified `won` CLI, JSON Diagnostics, AI Tooling & LSP | `IMPLEMENTED` | [`docs/phase-3/PHASE-3-FINAL-ACCEPTANCE.md`](docs/phase-3/PHASE-3-FINAL-ACCEPTANCE.md) |
| Phase 4 | Capability Audit (`WON-SEC-001`), `--hardened`, Fuzzing & TSan | `IMPLEMENTED` | [`docs/phase-4/acceptance-report.md`](docs/phase-4/acceptance-report.md) |
| Phase 5 | **WON v1.0.0 Public Release** (Edition `2026`, Packager, Benchmarks) | `IMPLEMENTED` | [`docs/phase-5/v1.0-release-notes.md`](docs/phase-5/v1.0-release-notes.md) |
| Phase 6 | **Embedded Python Integration** (Zero-IPC C-API & `PyMemoryView`) | `IMPLEMENTED` | [`docs/phase-6/acceptance-report.md`](docs/phase-6/acceptance-report.md) |
| Phase 7 | Direct LLVM/QBE Backend, Package Manager & Ecosystem Crates | `PLANNED` | [`docs/roadmap.md`](docs/roadmap.md) |

## Documentation

- **Architecture & Vision**: [`docs/vision.md`](docs/vision.md) • [`docs/compiler-architecture.md`](docs/compiler-architecture.md) • [`docs/memory-model.md`](docs/memory-model.md) • [`docs/security-model.md`](docs/security-model.md)
- **Language Specification**: [`docs/language-spec/README.md`](docs/language-spec/README.md)
- **Standard Library Reference**: [`std/README.md`](std/README.md)
- **Bootstrap & Go Retirement**: [`bootstrap/seed/README.md`](bootstrap/seed/README.md) • [`docs/self-hosting/GO-RETIREMENT-RECORD.md`](docs/self-hosting/GO-RETIREMENT-RECORD.md)
- **Architecture Decision Records**: [`docs/decisions/ADR-001-c-codegen-backend.md`](docs/decisions/ADR-001-c-codegen-backend.md) through [`ADR-012`](docs/decisions/ADR-012-native-string-aggregate-layout-and-allocator.md)
- **Contributing & Governance**: [`CONTRIBUTING.md`](CONTRIBUTING.md) • [`GOVERNANCE.md`](GOVERNANCE.md) • [`SECURITY.md`](SECURITY.md) • [`AGENTS.md`](AGENTS.md)
