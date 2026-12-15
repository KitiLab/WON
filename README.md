<div align="center">

<img src="docs/assets/won-logo.svg" alt="WON Programming Language Logo" width="260" />

<br />

**Pythonic clarity. C-class native speed. Zero garbage collector. Zero GIL. Zero-IPC embedded Python.**

[![Version](https://img.shields.io/badge/version-v3.0.0--selfhosted-51B57F?style=for-the-badge)](docs/roadmap.md)
[![Edition](https://img.shields.io/badge/edition-2026-0A0F0D?style=for-the-badge)](docs/phase-5/v1.0-stability-guarantee.md)
[![Backends](https://img.shields.io/badge/backends-C11%20%7C%20LLVM%20IR%20%7C%20QBE-10B981?style=for-the-badge)](docs/compiler-architecture.md)
[![Bootstrap](https://img.shields.io/badge/bootstrap-100%25%20Go--Free%20Seed-3A9464?style=for-the-badge)](docs/self-hosting/GO-RETIREMENT-RECORD.md)
[![Safety](https://img.shields.io/badge/safety-ASan%2BUBSan%20%7C%20TSan%200%20Races-f59e0b?style=for-the-badge)](docs/phase-4/acceptance-report.md)
[![Docs](https://img.shields.io/badge/docs-kitilab.github.io%2FWON-0ea5e9?style=for-the-badge)](https://kitilab.github.io/WON/)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MIT-64748b?style=for-the-badge)](LICENSE)

[Quickstart](#quickstart) • [Highlights](#why-won) • [Benchmarks](#verified-benchmarks) • [Embedded Python](#zero-ipc-embedded-python) • [Architecture](#architecture) • [Docs Site](https://kitilab.github.io/WON/)

</div>

---

## Why WON?

WON is a **100% self-hosted, natively compiled systems programming language** built for engineers and AI coding agents who want Python-level ergonomics with C-class native performance and compile-time memory safety.

| Capability | What WON Delivers |
|---|---|
| **Multi-Backend Native Speed** | Verified Typed IR (TIR) compiles to portable **C11** (`--backend=c11`), direct **LLVM IR** with borrow-checker `noalias` attributes (`--backend=llvm`), or fast **QBE IL** (`--backend=qbe`)—producing **14.5 KB** stripped binaries with **0.39 ms** startup and zero GC pauses. |
| **Compile-Time Ownership** | Affine moves, cross-block NLL borrow checking (`WON-MEM-001`..`006`), deterministic `Drop` elaboration, exhaustive payload-enum `match`, generic ownership + trait bounds (`WON-TRT-003`), and `--hardened` builds. |
| **Hardware SIMD & AI Runtime** | AVX2/FMA & Apple Silicon ARM64 NEON tensor kernels (`dot_f64`, `dot_f32`, `cosine_sim_f64`, `axpy_f64`, `matmul_f64`, `bf16`/`f16`), O(1) bump `Arena`, lock-free `SpscI64`, and POSIX `poll(2)` event loop. |
| **Zero-GIL Concurrency** | Structured `pthread` `Scope`, `AtomicI64`, `Mutex[T].with_lock`, bounded `ChanI64`, and lock-free `SpscI64` verified with ThreadSanitizer (**0 data races**). |
| **Zero-IPC Embedded Python** | Embed CPython directly in native WON binaries (`std::python::cpython`) and share zero-copy buffers with NumPy/PyTorch/JAX via `PyMemoryView`, Apache Arrow C Data (`std::python::arrow`), and DLPack v1.0 (`std::python::dlpack`). |
| **AI-Native Toolchain & LSP** | Zero-Python native `won` CLI (`compiler/won/main.won`) with structured JSON diagnostics, `won query`, `won fix`, `won explain`, sparse package registry (`won publish` / `won add pkg@^1.0` / `won update`), live `won lsp`, and VS Code extension (`editors/vscode/`). |
| **100% Self-Hosted (Go Retired)** | Cold-bootstraps in ~15 seconds from a single plain-text C11 seed ([`bootstrap/seed/wonc.won.c`](bootstrap/seed/wonc.won.c)) with zero checked-in binaries; Stage 2 and Stage 3 converge bit-for-bit. |

## Quickstart

WON requires **only a standard C11 compiler (`clang` or `gcc`)**—zero Go, zero Python runtime dependency, and zero LLVM SDK download.

### 1. Install

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
```

<details>
<summary>Alternative: Cold Bootstrap from Source (~15 seconds)</summary>

```bash
git clone https://github.com/KitiLab/WON.git && cd WON
sh install.sh --verify
export PATH="$HOME/.won/bin:$PATH"
```

</details>

### 2. Write & Compile (C11, Direct LLVM IR, or QBE)

```python
// hello.won
enum Shape:
    Circle(i64)
    Rect(i64, i64)
    Empty

fn area(s: Shape) -> i64:
    return match s:
        Shape::Circle(r) => r * r * 3
        Shape::Rect(w, h) => w * h
        Shape::Empty => 0

fn main() -> i32:
    let res: Option[i64] = Option::Some(area(Shape::Rect(6, 7)))
    println(f"Hello from WON v3.0! area={res.unwrap()}")
    return 0
```

```bash
# Default portable C11 native build
wonc build --release -o /tmp/hello hello.won && /tmp/hello

# Direct LLVM IR backend (with borrow-checker noalias attributes)
wonc build --backend=llvm --release -o /tmp/hello_llvm hello.won

# Inspect emitted LLVM IR or QBE IL directly
wonc build --emit-llvm -o /tmp/hello hello.won
wonc build --emit-qbe  -o /tmp/hello hello.won
```

### 3. Run the Full 8-Gate Verification Suite

```bash
bash tools/verify_all.sh
```

Verifies cold C11 seed bootstrap (`Stage 2 == Stage 3` bit-identical C11), **28/28** golden suites (native + ASan+UBSan), self-hosted regression suite, native `won` CLI/LSP/AI loop, Markdown link integrity, Phase 4 capability audit + fuzzer + TSan 0-race gate, standalone release bundle, and Phase 6 embedded Python zero-copy.

## Verified Benchmarks

Measured on `Linux x86_64` (15-trial median, equal `-O3` + symbol stripping across all compiled languages, pure-WON `Vec[i64]` & `HashMap[i64, i64]` loops with zero C-intrinsic shortcuts). Reproducible via `python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15`.

<p align="center">
  <img src="docs/assets/won-benchmarks.svg" alt="WON v3.0 Fair Benchmarks — WON vs C vs C++ vs Rust vs Python" width="100%" />
</p>

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (`--release`)** | **1.131** | **4.984** | **7.286** | **6.936** | **0.393** | **135.9** | **14,512** |
| **C (C11 `-O3 -s`)** | 1.159 | 5.176 | 7.373 | 5.996 | 0.570 | 85.9 | 14,504 |
| **C++17 (`-O3 -s`)** | 1.155 | 5.235 | 12.725 | 4.578 | 0.400 | 559.0 | 18,792 |
| **Rust (`-C opt-level=3 -C strip=symbols`)** | 1.790 | 4.977 | 9.057 | 4.908 | 0.568 | 268.2 | 355,768 |
| **Python 3** | 68.635 | 296.183 | 93.362 | 15.549 | 10.073 | — | — |

> Full report & JSON data: [`benchmarks/v1_5_suite/REPORT.md`](benchmarks/v1_5_suite/REPORT.md) • Multi-core HPC suite: [`benchmarks/v2_1_hpc/run_hpc_bench.py`](benchmarks/v2_1_hpc/run_hpc_bench.py)

## Zero-IPC Embedded Python

Embed CPython in-process and mutate WON heap arrays in place via CPython's Buffer Protocol (`PyMemoryView_FromMemory`) with zero serialization or copy overhead ([`examples/phase6_embedded_python/main.won`](examples/phase6_embedded_python/main.won)):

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

    let _b = cpython::bind_i64buf_zerocopy("won_tensor", &mut tensor, true)
    let _r = cpython::run("v = won_tensor.cast('q')\nfor i in range(len(v)): v[i] *= 2\n")
    let total = cpython::eval_i64("sum(v)", 0 as i64)

    let _c = cpython::run("del v, won_tensor")
    let _f = cpython::finalize()
    vec::i64buf_free(&mut tensor)
    return 0
```

## Architecture

<p align="center">
  <img src="docs/assets/won-architecture.svg" alt="WON Self-Hosted Compiler & Ecosystem Architecture" width="100%" />
</p>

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
| `std::python` | `cpython` (GIL-safe embedded CPython & `PyMemoryView`), `arrow` (Apache Arrow C Data), `dlpack` (DLPack v1.0) |
| `std::security` | `sandbox` (OS process hardening `PR_SET_NO_NEW_PRIVS` / `rlimit` / `umask`) |
| `std::strings`, `std::json`, `std::path`, `std::env`, `std::time`, `std::process`, `std::test` | `String`, UTF-8, FNV-1a, JSON, paths, env, monotonic clock, `posix_spawnp`, assertions |

## Roadmap Status

| Phase | Milestone | Status | Report |
|---|---|---|---|
| Phase 0–1 | Foundation, Formal Grammar & Semantic Spec | `IMPLEMENTED` | [`docs/language-spec/README.md`](docs/language-spec/README.md) |
| Phase 2 | Ownership/NLL, Drop Elaboration, TIR & Self-Hosting | `IMPLEMENTED` | [`docs/self-hosting/GO-RETIREMENT-RECORD.md`](docs/self-hosting/GO-RETIREMENT-RECORD.md) |
| Phase 3 | Unified `won` CLI, JSON Diagnostics, AI Tooling & LSP | `IMPLEMENTED` | [`docs/phase-3/PHASE-3-FINAL-ACCEPTANCE.md`](docs/phase-3/PHASE-3-FINAL-ACCEPTANCE.md) |
| Phase 4 | Capability Audit (`WON-SEC-001`), `--hardened`, Fuzzing & TSan | `IMPLEMENTED` | [`docs/phase-4/acceptance-report.md`](docs/phase-4/acceptance-report.md) |
| Phase 5 | **WON v1.0.0 Public Release** (Edition `2026`, Packager, Benchmarks) | `IMPLEMENTED` | [`docs/phase-5/v1.0-release-notes.md`](docs/phase-5/v1.0-release-notes.md) |
| Phase 6 | **Embedded Python Integration** (Zero-IPC C-API & `PyMemoryView`) | `IMPLEMENTED` | [`docs/phase-6/acceptance-report.md`](docs/phase-6/acceptance-report.md) |
| Phase 7 | **Direct LLVM/QBE Backends, SIMD Tensors, Sparse Registry & LSP v3.0** (`v3.0.0`) | `IMPLEMENTED` | [`docs/registry.md`](docs/registry.md) |

## Documentation

- **Live Docs Site**: [`https://kitilab.github.io/WON/`](https://kitilab.github.io/WON/)
- **Language Specification**: [`docs/language-spec/README.md`](docs/language-spec/README.md) • **Standard Library**: [`std/README.md`](std/README.md) • **Sparse Registry & LSP**: [`docs/registry.md`](docs/registry.md)
- **Architecture**: [`docs/compiler-architecture.md`](docs/compiler-architecture.md) • [`docs/memory-model.md`](docs/memory-model.md) • [`docs/security-model.md`](docs/security-model.md) • [`docs/decisions/ADR-001-c-codegen-backend.md`](docs/decisions/ADR-001-c-codegen-backend.md)–[`ADR-012`](docs/decisions/ADR-012-native-string-aggregate-layout-and-allocator.md)
- **Contributing & Governance**: [`CONTRIBUTING.md`](CONTRIBUTING.md) • [`GOVERNANCE.md`](GOVERNANCE.md) • [`SECURITY.md`](SECURITY.md) • [`AGENTS.md`](AGENTS.md)
