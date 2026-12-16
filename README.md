<div align="center">

<img src="docs/assets/won-logo.svg" alt="WON Programming Language Logo" width="260" />

<br />

**Pythonic clarity. C11-class native speed. Zero garbage collector. Zero GIL. 100% self-hosted.**

[![Version](https://img.shields.io/badge/version-v3.3.0-51B57F?style=for-the-badge)](VERSION)
[![Edition](https://img.shields.io/badge/edition-2026-0A0F0D?style=for-the-badge)](docs/phase-5/v1.0-stability-guarantee.md)
[![Backends](https://img.shields.io/badge/backends-C11%20%7C%20Native%20%7C%20KATS-0D9488?style=for-the-badge)](docs/native-backend.md)
[![Bootstrap](https://img.shields.io/badge/bootstrap-100%25%20Go--Free%20Seed-3A9464?style=for-the-badge)](docs/self-hosting/GO-RETIREMENT-RECORD.md)
[![Safety](https://img.shields.io/badge/safety-ASan%2BUBSan%20%7C%20TSan%200%20Races-f59e0b?style=for-the-badge)](docs/phase-4/acceptance-report.md)
[![Docs](https://img.shields.io/badge/docs-kitilab.github.io%2FWON-0ea5e9?style=for-the-badge)](https://kitilab.github.io/WON/)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MIT-64748b?style=for-the-badge)](LICENSE)

[Quickstart](#quickstart) • [Highlights](#why-won) • [Backends](#compiler-backends) • [Benchmarks](#verified-benchmarks) • [Embedded Python](#embedded-python) • [Architecture](#architecture) • [Docs Site](https://kitilab.github.io/WON/)

</div>

---

## Why WON?

WON is a **100% self-hosted, natively compiled systems programming language** designed for engineers and AI coding agents who want indentation-based Pythonic ergonomics with C-class native performance, compile-time ownership checks, and sub-second builds.

| Area | What WON Delivers Today (`v3.3.0`) |
|---|---|
| **Portable C11 Native Core** | Self-hosted `.won -> TIR -> C11` compiler (`compiler/wonc/`) emits `restrict`-annotated C11 compiled by `clang` or `gcc` into **14.5 KB** stripped binaries with **0.40 ms** startup and zero GC pauses. |
| **Self-Hosted Native `x86_64` Backend** | Direct `.won -> SSA IR -> Opt (Passes 1–17) -> RegAlloc -> x86_64` / `aarch64` codegen (`--backend=native`, [`docs/native-backend.md`](docs/native-backend.md)) with zero LLVM/Clang/QBE codegen: **4.5×–5× faster builds** (`26.8 ms` vs. `131.0 ms`), **29/29** golden tests, fixed-width wrapping parity with C11, and bit-identical Stage 2 == Stage 3 self-hosting on macOS & Linux. |
| **Ownership & NLL Checking** | Affine moves, backward-CFG fixed-point NLL borrow checking (`WON-MEM-001`..`006`), call-move disarm (`__won_move`), deterministic LHS drop-before-overwrite, exhaustive payload-enum `match`, and trait-bounded generics (`WON-TRT-003`). |
| **100% Self-Hosted (Go Retired)** | Cold-bootstraps in ~15 seconds from a single plain-text C11 seed ([`bootstrap/seed/wonc.won.c`](bootstrap/seed/wonc.won.c)) with zero checked-in binaries; Stage 2 and Stage 3 converge bit-for-bit on both C11 and Native `x86_64`. |
| **Zero-GIL Concurrency & SIMD** | Structured `pthread` `Scope`, `AtomicI64`, `Mutex[T].with_lock`, bounded `ChanI64`, lock-free `SpscI64` (**0 TSan data races**), plus AVX2/NEON SIMD tensor kernels (`dot_f64`, `dot_f32`, `cosine_sim_f64`, `axpy_f64`, 32×32 tiled `matmul_f64`). |
| **In-Process Embedded Python** | Embed CPython directly inside native WON binaries (`std::python::cpython`) with direct `PyMemoryView` buffer sharing (zero-IPC in-process mutation) and C-ABI export adapters for Apache Arrow (`std::python::arrow`) and DLPack (`std::python::dlpack`). |
| **Native AI-Ready Toolchain** | Zero-Python native `won` CLI (`compiler/won/main.won`) with structured JSON diagnostics, `won query`, `won fix`, `won explain`, sparse package registry (`won publish` / `won add` / `won update`), `won bridge` (Rust/Python/C++ FFI scaffolding), `won lsp`, and VS Code extension (`editors/vscode/`). |
| **Security & Process Hardening** | Static capability audit (`WON-CAP-001` / `WON-SEC-001`), `--hardened` compiler flags, overflow-checked C runtime (`won_rt.h`), and OS process hardening (`std::security::sandbox`: `PR_SET_NO_NEW_PRIVS`, `RLIMIT_CORE=0`, `umask`). |

## Quickstart

WON requires **only a standard C11 compiler (`clang` or `gcc`)**: no Go, no Python runtime dependency, and no LLVM SDK download.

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

### 2. Write & Compile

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
    println(f"Hello from WON v3.3! area={res.unwrap()}")
    return 0
```

```bash
# Default production C11 build
wonc build --release -o /tmp/hello hello.won && /tmp/hello

# Direct self-hosted x86_64 native backend (zero C/LLVM/QBE codegen, ~5x faster builds)
wonc build --backend=native -o /tmp/hello_nat hello.won && /tmp/hello_nat

# Structured diagnostics & toolchain check
won doctor
won check --format=json hello.won
```

### 3. Run the 8-Gate Verification Suite

```bash
bash tools/verify_all.sh
```

Verifies cold C11 seed bootstrap (`Stage 2 == Stage 3` bit-identical C11), **29/29** golden test suites (native + ASan+UBSan), self-hosted regression suite, native `won` CLI/LSP/AI loop, Markdown link integrity, Phase 4 capability audit + fuzzer + TSan 0-race gate, standalone release bundle, and Phase 6 embedded Python.

## Compiler Backends

WON separates its production C11 backend, its self-hosted direct `x86_64` native backend, and its experimental IR backends so there are no surprises when compiling full programs:

| Backend | Flag | Status | Supported Scope |
|---|---|---|---|
| **C11** | `--backend=c11` *(default)* | **Production** | Full WON Edition 2026 language: structs, payload enums, `match`, generics, traits, NLL ownership + `Drop`, `std/`, C FFI, `--hardened`, Linux x86_64/ARM64, macOS ARM64/x86_64, WASI (`--target=wasm32-wasi`). |
| **Native (`x86_64` / `aarch64`)** | `--backend=native` / `--emit-asm` | **Self-Hosted (Passes 1–17)** | Direct SSA IR + 17-pass optimizer + linear-scan regalloc + Mach-O/ELF `x86_64` & `aarch64` emitters ([`docs/native-backend.md`](docs/native-backend.md)). Passes **29/29** golden tests, wraps fixed-width integers identically to C11, and self-hosts bit-identically (Stage 2 == Stage 3). |
| **KATS Native (`x86_64` / `aarch64`)** | `--backend=kats` / `--emit-asm` | **Self-Hosted (Dominator-SSA + SIMD IR)** | **K**ernel **A**OT **T**race & **S**IMD optimizer (`compiler/wonc/codegen/kats/`): Cooper-Harvey-Kennedy dominator tree, pre-TRE recurrence specialization, dominator GVN + memory forwarding, LICM + dead-loop elimination, dominated bounds-check elimination, and portable `v128` SSE2/NEON IR. Beats GCC `-O3` on `fib_30` (`1.067 ms` vs `1.168 ms`) & `fnv1a_5m` (`5.127 ms` vs `5.157 ms`), **1.36× faster** overall than `--backend=native`, passes **29/29** golden tests, and self-hosts bit-identically (Stage 2 == Stage 3). |
| **LLVM IR** | `--backend=llvm` / `--emit-llvm` | **Experimental** | Scalar `i64`/function/control-flow/reference subset with `noalias` on `&mut T`. Unsupported constructs fail fast with `WON-BE-001`. |
| **QBE IL** | `--backend=qbe` / `--emit-qbe` | **Experimental** | Scalar `i64`/function/control-flow subset for fast prototyping. Unsupported constructs fail fast with `WON-BE-001`. |

## Verified Benchmarks

Measured on `Linux x86_64` (15-trial median, equal `-O3` + symbol stripping across C-toolchain compiled languages, direct `--backend=native` for `WON (Native x86_64)`, pure-WON `Vec[i64]` & `HashMap[i64, i64]` loops with zero C-intrinsic shortcuts). Zig and Go are optional and report `NOT INSTALLED` when absent on the host. Reproducible via `python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15`.

<p align="center">
  <img src="docs/assets/won-benchmarks.svg" alt="WON v3.3.0 Fair Benchmarks - WON C11 & Native x86_64 vs C, C++, Rust, Python" width="100%" />
</p>

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (C11 `--release`)** | **1.168** | 5.058 | **5.494** | 5.602 | 0.396 | 135.3 | **14,512** |
| **WON (`--backend=native`)** | 2.260 | **4.951** | 10.100 | 8.679 | **0.390** | **30.0** | 108,600 |
| **C (C11 `-O3 -s`)** | 1.120 | 4.953 | 5.022 | 4.634 | 0.392 | 87.4 | 14,504 |
| **C++17 (`-O3 -s`)** | 1.151 | 5.144 | 14.125 | 5.138 | 0.396 | 429.2 | 18,792 |
| **Rust (`-C opt-level=3 -C strip=symbols`)** | 2.002 | 4.966 | 7.354 | 4.387 | 0.532 | 282.2 | 355,816 |
| **Python 3** | 70.289 | 312.435 | 99.464 | 17.553 | 10.251 | — | — |

> Full report & JSON data: [`benchmarks/v1_5_suite/REPORT.md`](benchmarks/v1_5_suite/REPORT.md) • Native backend pass progression (Passes 1–17): [`docs/native-backend.md`](docs/native-backend.md) • Multi-core HPC suite: [`benchmarks/v2_1_hpc/run_hpc_bench.py`](benchmarks/v2_1_hpc/run_hpc_bench.py)

## Embedded Python

Embed CPython in-process and mutate WON heap buffers directly via CPython's Buffer Protocol (`PyMemoryView_FromMemory`) with zero IPC or serialization ([`examples/phase6_embedded_python/main.won`](examples/phase6_embedded_python/main.won)). Release Python views before freeing the backing WON buffer:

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
  <img src="docs/assets/won-architecture.svg" alt="WON v3.3.0 Self-Hosted Compiler & Native Backend Architecture" width="100%" />
</p>

## Standard Library (`std/`)

| Module | Capabilities |
|---|---|
| `std::core` | `memory` (allocator primitives), `math` (`min`, `max`, `clamp`, `abs`, `gcd`, `pow`, `popcount`) |
| `std::gpu` | `gpu` (CUDA-free portable compute: Apple Metal MSL & Vulkan/WebGPU WGSL kernel emission + `vec_add_f32`, `saxpy_f32`, `relu_f32`, `matmul_f32`) |
| `std::math` | `tensor` (AVX2/NEON SIMD `dot_f64`, `dot_f32`, `cosine_sim_f64`, `axpy_f64`, 32×32 tiled `matmul_f64`, `bf16`/`f16`) |
| `std::mem` | `arena` (O(1) bump allocator `Arena`, `arena_alloc`, `arena_reset`) |
| `std::crypto` | `sha256` (pure-WON FIPS 180-4 SHA-256 `sha256_hex`, `sha256_str`) |
| `std::io`, `std::fs` | `files`, `stdio`, `fs` (file/dir ops, secure temp paths) |
| `std::collections` | `vec` (`ByteBuf`, `I64Buf` with overflow guards), `hashmap` (`HashMapI64` with aligned 64-bit slots), `arena` (`BumpArena` O(1) bump allocator + `SlotPool` stable-handle pool) |
| `std::sync` | Zero-GIL `pthread` `Scope`, `AtomicI64`, `Mutex[T]`, `ChanI64`, lock-free `SpscI64` |
| `std::net` | `tcp` (loopback POSIX TCP listener & client), `poller` (non-blocking POSIX `poll(2)` event loop) |
| `std::python` | `cpython` (in-process CPython & `PyMemoryView`), `arrow` (Arrow C Data adapter), `dlpack` (DLPack tensor adapter) |
| `std::security` | `sandbox` (OS process hardening: `PR_SET_NO_NEW_PRIVS`, `RLIMIT_CORE=0`, `umask`) |
| `std::strings`, `std::json`, `std::path`, `std::env`, `std::time`, `std::process`, `std::test` | `String`, UTF-8, FNV-1a, JSON, paths, env, monotonic clock, `posix_spawnp`, assertions |

## Documentation & Community

- **Documentation Site**: [`https://kitilab.github.io/WON/`](https://kitilab.github.io/WON/) (English)
- **Language Spec & Stdlib**: [`docs/language-spec/README.md`](docs/language-spec/README.md) • [`std/README.md`](std/README.md) • [`docs/registry.md`](docs/registry.md)
- **Compiler & Security**: [`docs/compiler-architecture.md`](docs/compiler-architecture.md) • [`docs/native-backend.md`](docs/native-backend.md) • [`docs/memory-model.md`](docs/memory-model.md) • [`docs/security-model.md`](docs/security-model.md) • [`docs/decisions/ADR-001-c-codegen-backend.md`](docs/decisions/ADR-001-c-codegen-backend.md)–[`ADR-012`](docs/decisions/ADR-012-native-string-aggregate-layout-and-allocator.md)
- **Governance**: [`CONTRIBUTING.md`](CONTRIBUTING.md) • [`GOVERNANCE.md`](GOVERNANCE.md) • [`SECURITY.md`](SECURITY.md) • [`AGENTS.md`](AGENTS.md)
