<div align="center">

<img src="docs/assets/won-logo.svg" alt="WON Programming Language Logo" width="260" />

<br />

**Pythonic clarity. C11-class native speed. Zero garbage collector. Zero GIL. 100% self-hosted.**

[![Version](https://img.shields.io/badge/version-v4.2.0%20KATS%20Hyperion-51B57F?style=for-the-badge)](VERSION)
[![Edition](https://img.shields.io/badge/edition-2026-0A0F0D?style=for-the-badge)](docs/language-spec/versioning-and-compatibility.md)
[![Backends](https://img.shields.io/badge/backends-C11%20%7C%20KATS%20Turbo-0D9488?style=for-the-badge)](docs/native-backend.md)
[![Bootstrap](https://img.shields.io/badge/bootstrap-100%25%20Self--Hosted-3A9464?style=for-the-badge)](docs/compiler-architecture.md)
[![Safety](https://img.shields.io/badge/safety-63%2F63%20Audit%20Hardened%20%7C%20Proof--Carrying-f59e0b?style=for-the-badge)](docs/security-model.md)
[![Docs](https://img.shields.io/badge/docs-kitilab.github.io%2FWON-0ea5e9?style=for-the-badge)](https://kitilab.github.io/WON/)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MIT-64748b?style=for-the-badge)](LICENSE)

[Quickstart](#quickstart) • [Highlights](#why-won) • [Backends](#compiler-backends) • [Benchmarks](#verified-benchmarks) • [Embedded Python](#embedded-python) • [Architecture](#architecture) • [Docs Site](https://kitilab.github.io/WON/)

</div>

---

## Why WON?

WON is a **100% self-hosted, natively compiled systems programming language** designed for engineers and AI coding agents who want indentation-based Pythonic ergonomics with C-class native performance, compile-time ownership checks, proof-carrying optimization, and sub-second builds.

| Area | What WON Delivers Today (`v4.2.0 KATS Hyperion`) |
|---|---|
| **KATS Hyperion Native Backend (`x86_64` & `aarch64`)** | Direct `.won -> SSA IR -> KATS Opt -> Loop-Weighted 12-GPR RegAlloc -> x86_64/aarch64` ([`docs/native-backend.md`](docs/native-backend.md)) with zero LLVM/GCC/Clang codegen: **8-wide (`4× v128`, 64 B cache-line) strength-reduced SIMD**, **16-way SwissTable SSE2/NEON SIMD** (`5.030 ms` `hashmap_100k` — beats C), **#1 fastest `fib_30` (`0.634 ms` — 1.8× faster than C, 3.3× faster than Rust)**, dominator-exact loop alignment, trampoline forwarding, non-zero `bsfq` elision, **18.7 ms** builds (**4.7× faster than GCC, 40.6× faster than Rust**) via direct `/usr/bin/ld` + SHA-256 `.o` cache, self-hosted `x86_enc.won` encoder, **31/31** golden tests, and bit-identical Stage 2 == Stage 3 self-hosting. |
| **Comptime IR VM (`wonc eval`)** | Deterministic, gas-metered SSA interpreter (`eval.won`) with automatic purity classification and compile-time constant-call folding — evaluates pure WON programs directly on IR in ~2 ms (`112` steps on the comptime suite). |
| **Proof-Carrying Optimizer (`--emit-proofs`)** | Formal SSA value-range, non-null, division-safety, and stack-slot escape proofs (`prove.won`) that eliminate redundant checks and emit machine-auditable certificates (`21,246` non-escaping slots & `105` div-safe proofs on self-hosted `wonc`). |
| **AI-Native Semantic Graph (`wonc graph`)** | Zero-parser `won.graph/v1` JSON (`graph.won`) with SHA-256 content hashes, purity flags, block/value/slot metrics, call edges, and proof counts, plus `--diag-format=json`. |
| **Portable C11 Native Core** | Self-hosted `.won -> TIR -> C11` compiler (`compiler/wonc/`) emits `restrict`-annotated C11 compiled by `clang` or `gcc` into **14.5 KB** stripped binaries with **0.52 ms** startup, **7.419 ms** `array_sum_2m` (faster than C11, Rust, and C++17), and **31/31** strict `-Werror=int-conversion` parity. |
| **Ownership & NLL Checking** | Affine moves, backward-CFG fixed-point NLL borrow checking (`WON-MEM-001`..`006`), call-move disarm (`__won_move`), deterministic LHS drop-before-overwrite, exhaustive payload-enum `match`, and trait-bounded generics (`WON-TRT-003`). |
| **Security & Audit Hardening (`v4.2.0`)** | All **63/63** security & compiler audit findings remediated across 4 waves ([`docs/security-model.md`](docs/security-model.md)): user-private `0700`/`O_NOFOLLOW` + SHA-256 build cache, trusted root resolution, SHA-pinned CI actions, strict `as`/mutability/FFI/capability/parser-depth enforcement, KATS SIMD/loop/GVN/ABI/NaN fixes, and hardened C11 runtime + stdlib (`Vec`, `HashMap`, `BumpArena`, `SlotPool`, `sync`, `http`, Arrow/DLPack). |
| **100% Self-Hosted (Go Retired)** | Cold-bootstraps in ~15 seconds from a single plain-text C11 seed ([`bootstrap/seed/wonc.won.c`](bootstrap/seed/wonc.won.c)) with zero checked-in binaries; Stage 2 and Stage 3 converge bit-for-bit on both C11 and KATS Native. |
| **Zero-GIL Concurrency, SIMD & Embedded Python** | Structured `pthread` `Scope`, `AtomicI64`, `Mutex[T].with_lock`, lock-free `SpscI64` (**0 TSan data races**), AVX2/NEON tensor kernels, and in-process CPython embedding via `PyMemoryView` + Arrow/DLPack C-ABI adapters. |

## Quickstart

WON requires **only a standard C11 compiler (`clang` or `gcc`)**: no Go, no Python runtime dependency, and no LLVM SDK download.

### 1. Install

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
```

<details>
<summary>Alternative: Cold Bootstrap from Source (~15 seconds)</summary>

```bash
git clone https://github.com/KitiLab/WON.git && cd WON
sh install.sh --verify
export PATH="$HOME/.won/bin:$PATH"
```

</details>

### 2. Write, Evaluate, Prove & Compile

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
    println(f"Hello from WON v4.2.0 KATS Hyperion! area={res.unwrap()}")
    return 0
```

```bash
# Default production C11 build
wonc build --release -o /tmp/hello hello.won && /tmp/hello

# Direct self-hosted KATS Turbo native build with proof telemetry
wonc build --backend=kats --emit-proofs -o /tmp/hello_kats hello.won && /tmp/hello_kats

# Deterministic comptime IR VM evaluation
wonc eval tests/golden/v4_0_comptime_eval/test_v4_0_comptime_eval.won

# Export AI-native won.graph/v1 semantic graph JSON
wonc graph tests/golden/v4_0_proofs/test_v4_0_proofs.won | python3 -m json.tool
```

### 3. Run the 8-Gate Verification Suite

```bash
bash tools/verify_all.sh
```

Verifies cold C11 seed bootstrap (`Stage 1 == Stage 2` bit-identical C11), **31/31** golden test suites (KATS Stage 3 + strict C11), self-hosted regression suite, native `won` CLI/LSP/AI loop, Markdown link integrity, Phase 4 capability audit + fuzzer + TSan 0-race gate, standalone release bundle, and Phase 6 embedded Python.

## Compiler Backends

WON ships two production, 100% self-hosted backends with exact language and fixed-width integer wrapping parity:

| Backend | Flag | Target Scope | Highlights |
|---|---|---|---|
| **C11** | `--backend=c11` *(default)* | Linux `x86_64`/`aarch64`, macOS `arm64`/`x86_64`, WASI (`--target=wasm32-wasi`) | Full WON Edition 2026 language, `restrict`-annotated C11, **14.5 KB** stripped binaries, `--hardened` security flags, and portable cold bootstrap seed. |
| **KATS Turbo Native** | `--backend=kats` / `--emit-asm` | Native `x86_64` (SSE2) & `aarch64` (NEON) Mach-O/ELF | **AETHER Turbo** (`compiler/wonc/codegen/kats/`): Loop-weighted 12-GPR regalloc, 16-way SwissTable SSE2/NEON SIMD (`pcmpeqb`/`pmovmskb`/`bsfq`), dead-function tree-shaking, direct fast linking (`mold`/`ld.lld`/`ld.gold`/`ld`) + SHA-256 `.o` cache & macOS `xcrun` shim bypass, `eval.won` comptime VM, `prove.won` proof engine, and `graph.won` semantic graph. **18.7 ms** builds, **18.3 KB** binaries, **31/31** golden tests, bit-identical Stage 2 == Stage 3 self-hosting ([`docs/native-backend.md`](docs/native-backend.md)). |

## Verified Benchmarks

Measured on `Linux x86_64` (15-trial median, equal `-O3` + symbol stripping across compiled languages, direct `--backend=kats` for `WON (KATS)`, pure-WON `Vec[i64]` & `HashMap[i64, i64]` loops with zero C-intrinsic shortcuts). Reproducible via `python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15`.

<p align="center">
  <img src="docs/assets/won-benchmarks.svg" alt="WON v4.2.0 KATS Hyperion Benchmarks — Vertical Bar Chart (WON KATS & C11 vs C, C++, Rust, Python)" width="100%" />
</p>

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** | **0.634** | 5.130 | 8.265 | 5.030 | 0.466 | **18.7** | 18,264 |
| **WON (C11 --release)** | 1.158 | **4.979** | **5.357** | 5.865 | 0.470 | 198.0 | 18,608 |
| **C (C11)** | 1.167 | 5.150 | 6.425 | 5.402 | **0.408** | 88.6 | **14,504** |
| **C++ (C++17)** | 1.111 | 5.008 | 13.310 | 4.813 | 0.435 | 495.5 | 18,792 |
| **Rust** | 2.114 | 5.245 | 6.681 | **4.732** | 0.629 | 759.7 | 355,816 |
| **Python 3** | 72.063 | 310.258 | 82.830 | 15.227 | 9.427 | — | — |

> Full interactive HTML/CSS charts & report: [`https://kitilab.github.io/WON/benchmarks-latest/`](https://kitilab.github.io/WON/benchmarks-latest/) • Raw report: [`benchmarks/v1_5_suite/REPORT.md`](benchmarks/v1_5_suite/REPORT.md) • KATS Native guide: [`docs/native-backend.md`](docs/native-backend.md)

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
  <img src="docs/assets/won-architecture.svg" alt="WON v4.2.0 KATS Hyperion Compiler & Native Backend Architecture" width="100%" />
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
- **Compiler & Security**: [`docs/compiler-architecture.md`](docs/compiler-architecture.md) • [`docs/native-backend.md`](docs/native-backend.md) • [`docs/memory-model.md`](docs/memory-model.md) • [`docs/security-model.md`](docs/security-model.md)
- **Governance**: [`CONTRIBUTING.md`](CONTRIBUTING.md) • [`GOVERNANCE.md`](GOVERNANCE.md) • [`SECURITY.md`](SECURITY.md) • [`AGENTS.md`](AGENTS.md)
