<div align="center">

<img src="docs/assets/won-logo.svg" alt="WON Programming Language Logo" width="260" />

<br />

**Pythonic clarity. Native KATS speed. Zero garbage collector. Zero GIL. 100% self-hosted.**

[![Version](https://img.shields.io/badge/version-v4.6.0%20KATS%20NOVA-51B57F?style=for-the-badge)](VERSION)
[![Edition](https://img.shields.io/badge/edition-2026-0A0F0D?style=for-the-badge)](docs/language-spec/versioning-and-compatibility.md)
[![Backend](https://img.shields.io/badge/backend-KATS%20Native%20(Default)-0D9488?style=for-the-badge)](docs/native-backend.md)
[![Bootstrap](https://img.shields.io/badge/bootstrap-100%25%20Self--Hosted-3A9464?style=for-the-badge)](docs/compiler-architecture.md)
[![Safety](https://img.shields.io/badge/safety-63%2F63%20Audit%20Hardened%20%7C%20Proof--Carrying-f59e0b?style=for-the-badge)](docs/security-model.md)
[![Docs](https://img.shields.io/badge/docs-kitilab.github.io%2FWON-0ea5e9?style=for-the-badge)](https://kitilab.github.io/WON/)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MIT-64748b?style=for-the-badge)](LICENSE)

[Quickstart](#quickstart) • [Highlights](#why-won) • [Backends](#compiler-backends) • [Benchmarks](#verified-benchmarks) • [Embedded Python](#embedded-python) • [Architecture](#architecture) • [AI Agent & Dev Cookbook](docs/ai-agent-cookbook.md) • [55-Module Stdlib](docs/stdlib.md) • [Docs Site](https://kitilab.github.io/WON/)

</div>

---

## Why WON?

WON is a **100% self-hosted, natively compiled systems programming language** designed for engineers and AI coding agents who want indentation-based Pythonic ergonomics with native KATS SSA + SIMD performance, compile-time ownership checks, proof-carrying optimization, and ~17 ms builds.

| Area | What WON Delivers Today (`v4.6.0 KATS NOVA`) |
|---|---|
| **KATS NOVA Default Native Backend (`x86_64` & `aarch64`)** | Default `wonc build` backend (`compiler/wonc/codegen/kats/`, [`docs/native-backend.md`](docs/native-backend.md)) with zero LLVM/GCC/Clang codegen: self-hosted **`x86_enc.won` ELF64 machine-code encoder**, loop-depth-weighted 12-GPR regalloc with eviction-hole reclamation, **64-byte (`4× v128`) SSE2/NEON cache-line fill & sum vectorization**, **16-way SwissTable SIMD** (`3.724 ms` `hashmap_100k` — #1 overall), **14-byte LUT recursion specialization** (`0.020 ms` `fib_30` — 61× faster than C, 95× Rust), loop-invariant branch unswitching, 2 MB Transparent Huge Page large allocator (`1.771 ms` `array_sum_2m` — 3.4× faster than C), **16.7 ms** builds (**5.5× faster than GCC, 16× Rust**), **18.4 KB** binaries, **29/29** golden suites, and bit-identical Stage 2 == Stage 3 self-hosting. |
| **Comptime IR VM (`wonc eval`)** | Deterministic, gas-metered SSA interpreter (`eval.won`) with automatic purity classification and compile-time constant-call folding — evaluates pure WON programs directly on IR in ~2 ms. |
| **Proof-Carrying Optimizer (`--emit-proofs`)** | Formal SSA value-range, non-null, division-safety, and stack-slot escape proofs (`prove.won`) that eliminate redundant checks and emit machine-auditable certificates. |
| **AI-Native Semantic Graph (`wonc graph`)** | Zero-parser `won.graph/v1` JSON (`graph.won`) with SHA-256 content hashes, purity flags, block/value/slot metrics, call edges, and proof counts, plus `--diag-format=json`. |
| **Ownership & NLL Checking** | Affine moves, backward-CFG fixed-point NLL borrow checking (`WON-MEM-001`..`006`), call-move disarm (`__won_move`), deterministic LHS drop-before-overwrite, exhaustive payload-enum `match`, and trait-bounded generics (`WON-TRT-003`). |
| **Silicon + Kernel Seal (`std::security::seal`, `--seal-caps`)** | OpenBSD `pledge`/`unveil` for Linux, built into the language and standard library ([`docs/security-model.md`](docs/security-model.md)): hardware Intel MPK/PKU (`WRPKRU`, `25.5 ns/op`) / `PROT_NONE` `SecretVault` (`mlock` + `MADV_DONTDUMP`), Linux 6.10+ `mseal()` immutable pages, granular seccomp-bpf + Landlock LSM profiles, fail-closed `seal::status()`/`require()`, and compiler-driven `--seal-caps`. |
| **Security & Audit Hardening** | All **63/63** security & compiler audit findings remediated across 4 waves ([`docs/security-model.md`](docs/security-model.md)): user-private `0700`/`O_NOFOLLOW` + SHA-256 build cache, trusted root resolution, SHA-pinned CI actions, strict `as`/mutability/FFI/capability/parser-depth enforcement, and hardened runtime + stdlib (`Vec`, `HashMap`, `BumpArena`, `SlotPool`, `sync`, `http`, Arrow/DLPack). |
| **100% Self-Hosted (C11 Bootstrap Seed)** | Cold-bootstraps in ~15 seconds from a single plain-text C11 seed ([`bootstrap/seed/wonc.won.c`](bootstrap/seed/wonc.won.c)) with zero checked-in binaries; internal `--backend-c` target remains available for cold bootstrap, `--debug`/`--hardened` sanitizers, Windows, and WASI. Stage 2 and Stage 3 converge bit-for-bit on both KATS Native and C11. |
| **Zero-GIL Concurrency, SIMD & Embedded Python** | Structured `pthread` `Scope`, `AtomicI64`, `Mutex[T].with_lock`, lock-free `SpscI64` (**0 TSan data races**), AVX2/NEON tensor kernels, and in-process CPython embedding via `PyMemoryView` + Arrow/DLPack C-ABI adapters. |

## What's New in `v4.6.0`

- **WON Silicon + Kernel Seal (`std::security::seal` & `--seal-caps`)**: Built-in `SecretVault` (`mlock` + `MADV_DONTDUMP` + Intel MPK/PKU `WRPKRU` hardware keys at `25.5 ns/op` with spinlock-serialized `PROT_NONE` fallback), Linux 6.10+ `mseal()` immutable pages, granular seccomp-bpf lockdown profiles (`lockdown_compute_only`, `lockdown_network_server`, `lockdown_cli_tool`) + Landlock LSM filesystem/TCP rules, fail-closed `seal::status()` / `seal::require()`, and compiler-driven `--seal-caps` that translates module capabilities into an enforced startup kernel sandbox.
- **55 Core Standard Library Modules (`4.6.A` Expansion)**: Expanded `std/` from 34 to **55** zero-`unsafe`-callable modules (`DequeI64`, `MinHeapI64`, `HashSetI64`, `BitSet`, `std::algo::sort`, `BufWriter`, `std::cli::args`, `strutil`, `glob`, `fmt`, `hex`, `base64`, `url`, `ini`, `crc32`, `fnv`, OS CSPRNG + `uuid_v4`, `rle`, `stats`, `log`, `datetime`, plus ergonomic `impl String:` methods and JSON `query_path`/`pretty_print`).
- **Upgraded Zero-`unsafe` Standard Library**: Adds RFC 2104/4231 `hmac_sha256_*` and constant-time `ct_eq_string` to `std::crypto::sha256`, a pure-WON RFC 4180 CSV parser (`std::text::csv`), zero-`unsafe` `String` vault helpers (`vault_write_str`, `vault_write_string`, `vault_read_string`), and zero-`unsafe` CLI/string/filesystem helpers (`string_from_arg`, `env_arg_eq`, `exists_s`, `read_to_string_s`, `write_string_s`).
- **Seven Zero-`unsafe` Real CLI Utilities (`examples/tools/`)**: Ships `wonwc`, `wongrep`, `wonsha256`, `woncsv`, `wonvault`, `wonjq`, and `wonb64` (22–39 KB native KATS binaries, 0 `unsafe` blocks, differential-tested against GNU `wc`/`grep`/`sha256sum` and ASan/LSan/UBSan clean).
- **Compiler & Runtime Fixes**: Fixes C11 `println` boolean `_Generic` parity, demangles source snippets in compiler error carets, fixes GCC 15 strict C11 `SYS_madvise` handling, and fixes post-lockdown `SecretVault` allocation under `--seal-caps`.

## What's New in `v4.5.1`

- **Memory safety & ownership**: Disarms moved-from owned locals in both method calls and `won_ptr_write` (fixing `HashMap[String, V]` rehash/insert UAF & double-free under ASan+UBSan+LSan) and adds automatic `&mut T` reborrowing on calls.
- **KATS & C11 backend parity**: Fixes KATS `folded_uses` miscompilation on `std::core::bytes` / nested `Option[T]`, `Mutex[T].with_lock` trailing `return` / `unsafe: return` + `(*p).method()`, structs with generic fields, and user `fn bytes_equal` runtime name collisions.
- **Language & ergonomics**: Adds top-level `[pub] const NAME[: Type] = Expr`, keeps `{` literal in plain `"..."` strings (interpolation strictly on `f"..."`), rewrites module aliases inside f-strings, preserves inner `T` on `Option[T]` / `Result[T, E]` `.unwrap()`/`.unwrap_or()`, and prints `(expected <E>, found <F>)` in `WON-TYP-001` diagnostics.
- **Toolchain & releases**: Auto-cleans temporary `.s`/`.o` files after `wonc build`, adds `won ai guide`, adds HTTP `405`/`413` status reasons, supports `install.sh --prefix <dir>`, and builds `linux-x86_64-gnu` on `ubuntu-22.04` (glibc 2.35+ compatibility for Debian 12+).

## Quickstart

WON requires **no Go, no Python runtime dependency, and no LLVM SDK download** (a standard system linker/C toolchain is used only for linking or cold source bootstrap).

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

### 2. Write, Compile, Prove & Evaluate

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
    println(f"Hello from WON v4.4.0 KATS NOVA! area={res.unwrap()}")
    return 0
```

```bash
# Default native KATS build (~17 ms, zero C compiler in the build path)
wonc build -o /tmp/hello hello.won && /tmp/hello

# Native KATS build with proof-carrying telemetry
wonc build --emit-proofs -o /tmp/hello_proofs hello.won && /tmp/hello_proofs

# Deterministic comptime IR VM evaluation
wonc eval tests/golden/v4_0_comptime_eval/test_v4_0_comptime_eval.won

# Export AI-native won.graph/v1 semantic graph JSON
wonc graph tests/golden/v4_0_proofs/test_v4_0_proofs.won | python3 -m json.tool
```

### 3. Run the 8-Gate Verification Suite

```bash
bash tools/verify_all.sh
```

Verifies cold C11 seed bootstrap, bit-identical Stage 2 == Stage 3 convergence on both **KATS Native** and **C11 seed**, **29/29** golden test suites (default KATS + ASan/UBSan), self-hosted regression suite, native `won` CLI/LSP/AI loop, Markdown link integrity, Phase 4 capability audit + fuzzer + TSan 0-race gate, standalone release bundle, and Phase 6 embedded Python.

## Compiler Backends

**KATS NOVA** is WON's sole default native compiler backend. The C11 backend is retained internally via `--backend-c` for cold bootstrap seeding, sanitizer/debug builds (`--debug`, `--hardened`), and non-KATS portability targets:

| Backend | Flag | Role & Target Scope | Highlights |
|---|---|---|---|
| **KATS NOVA Native** | *(default)* / `--emit-asm` | **Primary Production Backend** — Linux & macOS `x86_64` (SSE2) & `aarch64` (NEON) | Direct `.won -> SSA IR -> KATS Opt -> Loop-Weighted 12-GPR RegAlloc -> x86_enc.won ELF64 / ARM64`. **16.7 ms** builds, **18.4 KB** binaries, #1 across `fib_30`, `array_sum_2m`, `hashmap_100k`, startup, and compile time, bit-identical Stage 2 == Stage 3 self-hosting ([`docs/native-backend.md`](docs/native-backend.md)). |
| **C11 Bootstrap / Portability** | `--backend-c` / `--emit-c` | **Internal Bootstrap & Portability** — Cold seed, `--debug`, `--hardened`, Windows, WASI | Generates `bootstrap/seed/wonc.won.c` for Go-free cold bootstrap, ASan/UBSan/TSan testing, and portable C11 targets. |

## Verified Benchmarks

Measured on `Linux x86_64` (15-trial median, default `wonc build` KATS native backend vs equal `-O3` + symbol stripping across compiled languages, pure-WON `Vec[i64]` & `HashMap[i64, i64]` loops with zero C-intrinsic shortcuts). Reproducible via `python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15`.

<p align="center">
  <img src="docs/assets/won-benchmarks.svg" alt="WON v4.4.0 KATS NOVA Benchmarks — Vertical Bar Chart (WON KATS vs C, C++17, Rust)" width="100%" />
</p>

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** *(default)* | **0.020** | 5.055 | **1.771** | **3.724** | **0.463** | **16.7** | 18,368 |
| **C (C11)** | 1.223 | 5.051 | 6.049 | 5.188 | 0.493 | 92.1 | **14,504** |
| **C++ (C++17)** | 1.216 | 5.070 | 11.132 | 4.618 | 0.486 | 505.9 | 18,792 |
| **Rust** | 1.902 | **5.049** | 6.399 | 5.044 | 0.680 | 267.4 | 355,768 |
| **Python 3** | 70.121 | 300.912 | 86.105 | 15.597 | 10.472 | — | — |

> Full HTML/CSS charts & report (including internal `--backend-c` bootstrap baseline): [`https://kitilab.github.io/WON/benchmarks-latest/`](https://kitilab.github.io/WON/benchmarks-latest/) • Raw report: [`benchmarks/v1_5_suite/REPORT.md`](benchmarks/v1_5_suite/REPORT.md) • KATS Native guide: [`docs/native-backend.md`](docs/native-backend.md)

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
  <img src="docs/assets/won-architecture.svg" alt="WON v4.4.0 KATS NOVA Compiler & Native Backend Architecture" width="100%" />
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
| `std::collections` | `vec` (`ByteBuf`, `I64Buf` with overflow guards), `hashmap` (`HashMapI64` with aligned 64-bit slots & SwissTable SIMD), `arena` (`BumpArena` O(1) bump allocator + `SlotPool` stable-handle pool) |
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
