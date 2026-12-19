<div align="center">

<img src="docs/assets/won-logo.svg" alt="WON Programming Language" width="280" />

<br />

**Pythonic clarity. Native KATS speed. Hardware-sealed security. 100% self-hosted.**

[![Release](https://img.shields.io/badge/release-v4.6.0%20%2F%204.6.Z%20KATS%20NOVA-10B981?style=for-the-badge)](VERSION)
[![Edition](https://img.shields.io/badge/edition-2026-0B1218?style=for-the-badge)](docs/language-spec/versioning-and-compatibility.md)
[![Backend](https://img.shields.io/badge/backend-KATS%20Native%20(Default)-0D9488?style=for-the-badge)](docs/native-backend.md)
[![Security](https://img.shields.io/badge/security-Silicon%20%2B%20Kernel%20Seal-F59E0B?style=for-the-badge)](docs/security-model.md)
[![Stdlib](https://img.shields.io/badge/stdlib-59%20Core%20Modules-0EA5E9?style=for-the-badge)](docs/stdlib.md)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MIT-64748B?style=for-the-badge)](LICENSE)

[Quickstart](#quickstart) · [Silicon + Kernel Seal](#silicon--kernel-seal) · [Benchmarks](#verified-benchmarks) · [Architecture](#compiler-architecture) · [59-Module Stdlib](#standard-library-59-modules) · [7 CLI Tools](#native-cli-tools) · [Editors & IDEs](#editor--ide-support) · [Docs Site](https://kitilab.github.io/WON/)

</div>

---

## Why WON?

WON is a **100% self-hosted, natively compiled systems programming language** built for systems engineers and AI coding agents. It pairs indentation-based Pythonic ergonomics with native **KATS NOVA** SSA + SIMD code generation, compile-time ownership & NLL borrow checking, **Silicon + Kernel Seal** runtime isolation, zero garbage collection, zero GIL, and **~17 ms** native builds.

| Pillar | What WON `v4.6.0` (`4.6.Z-nova`) Delivers |
|---|---|
| **KATS NOVA Native Backend** | Default `wonc build` backend for **Linux & macOS (`x86_64` & `aarch64`)** with zero LLVM/GCC/Clang in the build path: self-hosted `x86_enc.won` ELF64 encoder, loop-depth-weighted 12-GPR regalloc, 64-byte (`4× v128`) SSE2/NEON vectorization, 16-way SwissTable SIMD, 14-byte LUT recursion specialization, and 2 MB THP large allocator. **16.7 ms** builds, **18.4 KB** binaries, bit-identical Stage 2 == Stage 3 self-hosting. |
| **Silicon + Kernel Seal** | Built-in layered isolation via [`std::security::seal`](docs/security-model.md) & `--seal-caps`: `SecretVault` (`mlock` + `MADV_DONTDUMP` + Intel MPK/PKU `WRPKRU` at `25.5 ns/op` or spinlock-serialized `PROT_NONE` fallback), Linux 6.10+ `mseal()` immutable pages, granular `seccomp-bpf` + Landlock LSM profiles, and fail-closed `seal::status()`/`require()`. |
| **Ownership & NLL Safety** | Affine move semantics, backward-CFG fixed-point NLL borrow checking (`WON-MEM-001`..`006`), deterministic `Drop`, exhaustive payload-enum `match`, trait-bounded generics, and **63/63** security & soundness audit findings remediated. |
| **59-Module Standard Library** | Zero-`unsafe`-callable API across 59 core modules (`regex`, `toml`, `yaml`, `ws`, `DequeI64`, `MinHeapI64`, `HashSetI64`, `BitSet`, `sort`, `BufWriter`, `cli::args`, `strutil`, `glob`, `fmt`, `csv`, `hex`, `base64`, `url`, `ini`, `sha256`/HMAC, `crc32`, `fnv`, CSPRNG + `uuid_v4`, `rle`, `stats`, `log`, `datetime`, `json`, `http`, `sync`, `gpu`, `cpython`/`arrow`/`dlpack`, `impl String`). |
| **Comptime VM, Proofs & AI Graph** | Gas-metered SSA interpreter (`wonc eval`), formal proof-carrying optimization (`--emit-proofs`), zero-parser `won.graph/v1` semantic graph (`wonc graph`), and machine-readable `--format=json` diagnostics. |
| **100% Self-Hosted, Go-Free** | Cold-bootstraps in ~15 seconds from a single plain-text C11 seed ([`bootstrap/seed/wonc.won.c`](bootstrap/seed/wonc.won.c)) with zero checked-in binaries. Internal `--backend-c` remains available for cold bootstrap and ASan/LSan/UBSan/TSan verification. |

---

## Quickstart

Prebuilt binaries ship for **Linux (`x86_64`, `arm64`)** and **macOS (`x86_64`, `arm64`)** — no Go, Python runtime, or LLVM SDK required.

### 1. Install

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
wonc version
```

<details>
<summary>Alternative: Cold Bootstrap from Source (~15 seconds)</summary>

```bash
git clone https://github.com/KitiLab/WON.git && cd WON
sh install.sh --verify
export PATH="$HOME/.won/bin:$PATH"
```

</details>

### 2. Write, Build, Prove & Inspect

```python
// hello.won — zero unsafe, exhaustive match, owned String methods
import std::strings::string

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
    var banner = string::string_from("WON 4.6.Z-nova KATS NOVA")
    println(f"{banner.as_str()} | area={res.unwrap()}")
    banner.release()
    return 0
```

```bash
# Default native KATS build (~17 ms, zero C compiler in the build path)
wonc build -o /tmp/hello hello.won && /tmp/hello

# Native KATS build with formal proof-carrying telemetry
wonc build --emit-proofs -o /tmp/hello_proofs hello.won && /tmp/hello_proofs

# Deterministic comptime SSA VM evaluation (~2 ms)
wonc eval tests/golden/v4_0_comptime_eval/test_v4_0_comptime_eval.won

# Export AI-native won.graph/v1 semantic graph JSON
wonc graph hello.won | python3 -m json.tool
```

### 3. Run the Full 8-Gate Verification Suite

```bash
bash tools/verify_all.sh
```

---

## Silicon + Kernel Seal

WON brings OpenBSD `pledge`/`unveil`-grade isolation directly into the compiler and standard library — callable with **zero `unsafe`** blocks ([`docs/security-model.md`](docs/security-model.md)):

<p align="center">
  <img src="docs/assets/won-silicon-seal.svg" alt="WON Silicon and Kernel Seal Architecture" width="100%" />
</p>

```python
// signer.won — Hardware-guarded SecretVault + irreversible seccomp-bpf lockdown
import std::crypto::sha256
import std::security::seal
import std::strings::string

fn main() -> i32:
    var vault = seal::vault_new(4096 as u64)
    let _ = seal::vault_write_str(&vault, 0 as u64, "signing-key-2026")

    // Irreversibly block execve, socket, openat, ptrace, and W+X mmap
    let _ = seal::lockdown_compute_only()

    var key = seal::vault_read_string(&vault, 0 as u64, 16 as u64)
    var msg = string::string_from("authorize:tx:9981")
    var mac = sha256::hmac_sha256_string(&key, &msg)
    mac.println()

    mac.release()
    msg.release()
    key.release()
    seal::vault_destroy(&mut vault)
    return 0
```

```bash
# Compile with compiler-driven startup capability sealing
wonc build --seal-caps -o /tmp/signer signer.won && /tmp/signer

# Verify hardware PKU, mseal(), seccomp-bpf, and Landlock on your host
bash tools/test_silicon_seal.sh
```

---

## Verified Benchmarks

Measured on `Linux x86_64` (15-trial median, default `wonc build` KATS native backend vs equal `-O3` + symbol stripping across compiled languages, pure-WON `Vec[i64]` & `HashMap[i64, i64]` loops with identical checksums). Reproducible via `python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15`.

<p align="center">
  <img src="docs/assets/won-benchmarks.svg" alt="WON v4.6.0 / 4.6.A KATS NOVA 15-Trial Fair Benchmarks" width="100%" />
</p>

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** *(default)* | **0.020** | 5.055 | **1.771** | **3.724** | **0.463** | **16.7** | 18,368 |
| **C (C11, gcc -O3)** | 1.223 | 5.051 | 6.049 | 5.188 | 0.493 | 92.1 | **14,504** |
| **C++ (C++17, g++ -O3)** | 1.216 | 5.070 | 11.132 | 4.618 | 0.486 | 505.9 | 18,792 |
| **Rust (-C opt-level=3)** | 1.902 | **5.049** | 6.399 | 5.044 | 0.680 | 267.4 | 355,768 |
| **Python 3** | 70.121 | 300.912 | 86.105 | 15.597 | 10.472 | — | — |

> Full report & interactive charts: [`docs/benchmarks-latest.md`](docs/benchmarks-latest.md) · Raw benchmark data: [`benchmarks/v1_5_suite/REPORT.md`](benchmarks/v1_5_suite/REPORT.md)

---

### Fair Real-World Workload: 50M-Byte FNV-1a Streaming Hash (`4.6.Z-nova`, Linux 6.12 x86_64)

All three compilers produce the bit-exact checksum `5161970922139477157` ([`benchmarks/v4_6_z_realworld/run_realworld_bench.py`](benchmarks/v4_6_z_realworld/run_realworld_bench.py)):

| Compiler | Compile Time (ms) | Run Time (ms) | Binary Size (bytes) |
| :--- | ---: | ---: | ---: |
| **WON `4.6.Z-nova` (KATS)** | **9.875** | **66.21** | **10,024** |
| **GCC `-O3` (C11)** | 37.217 | 67.469 | 15,960 |
| **Rust (`rustc -O`)** | 66.339 | 68.321 | 4,492,552 |

See the full four-phase engineering report and adversarial security audit in [`docs/RELEASE-4.6.Z-REPORT.md`](docs/RELEASE-4.6.Z-REPORT.md).

## Compiler Architecture

<p align="center">
  <img src="docs/assets/won-architecture.svg" alt="WON v4.6.0 / 4.6.A KATS NOVA Compiler Architecture" width="100%" />
</p>

| Backend | Flag | Supported Targets | Role |
|---|---|---|---|
| **KATS NOVA Native** | *(default)* / `--emit-asm` | Linux `x86_64`, `aarch64` · macOS `x86_64`, `aarch64` | Production native compiler: direct `.won → SSA IR → KATS Opt → x86_enc.won / ARM64` with `--seal-caps`, `--emit-proofs`, `wonc eval`, and `wonc graph`. |
| **C11 Bootstrap / Sanitizer** | `--backend-c` / `--emit-c` | Linux & macOS (strict C11 POSIX) | Cold bootstrap seed (`bootstrap/seed/wonc.won.c`) and `--debug` / `--hardened` ASan, LSan, UBSan, and TSan verification. |

---

## Standard Library (59 Modules)

Every high-level module in `std/` exposes a **zero-`unsafe`-callable API** verified under KATS Native and C11 ASan/LSan/UBSan. See the full API reference in [`docs/stdlib.md`](docs/stdlib.md) (`std/README.md`).

| Domain | Count | Modules & Key Capabilities |
|---|---:|---|
| **Core & Memory** | 5 | `core::{memory,math,bytes}`, `mem::arena`, `collections::arena` (`BumpArena`, generational `SlotPool`, LE/BE readers) |
| **Collections & Algorithms** | 7 | `collections::{vec,hashmap,deque,heap,hashset,bitset}`, `algo::sort` (`DequeI64`, `MinHeapI64`, `HashSetI64`, `BitSet`, hybrid sort, binary search, dedup) |
| **Strings, Text & CLI** | 7 | `strings::{string,utf8}` (`impl String` methods), `text::{strutil,glob,fmt,csv}` (RFC 4180 CSV, globs, human sizes), `cli::args` |
| **Encoding & Serialization** | 6 | `json::json` (DOM, `query_path`, `pretty_print`), `encoding::{hex,base64,url,ini}`, `compress::rle` |
| **Crypto & Randomness** | 5 | `crypto::{sha256,crc32,fnv,uuid}` (FIPS 180-4 SHA-256, HMAC-SHA256, `ct_eq_string`, IEEE CRC-32, OS CSPRNG + `uuid_v4`), `rand::rand` |
| **FS, I/O, Env, Time & Log** | 10 | `fs::fs`, `io::{files,stdio,buf}` (`BufWriter`, `stdin_read_line`), `path::path`, `env::env`, `process::process`, `time::{time,datetime}`, `log::log` (ISO-8601 + JSON) |
| **Security, Sync & Net** | 8 | `security::{seal,sandbox}` (`SecretVault`, `mseal_ro`, seccomp/Landlock), `sync::{sync,spsc,par}` (zero-GIL `pthread`, lock-free `SpscI64`), `net::{tcp,poller,http}` |
| **Math, GPU, Python & Test** | 7 | `math::{stats,tensor}` (AVX2/NEON), `gpu::gpu` (Metal MSL / WGSL), `python::{cpython,arrow,dlpack}`, `test::assert` |

---

## AI-Native Core (`4.6.Z-nova`)

WON ships compiler-backed AI-agent infrastructure directly inside the native `won` binary (zero external model weights, zero hallucinated APIs):

- **Native `won mcp` Server**: Stdio JSON-RPC 2.0 MCP server exposing `won_stdlib_lookup`, `won_check`, `won_seal_audit`, and `won_test_snippet` (5s timeout + cleanup) for Claude, Gemini, Cursor, and Zed.
- **Zero-Drift AI Specs**: [`ai/won.gbnf`](ai/won.gbnf) (formal GBNF grammar for constrained decoding), [`docs/llms.txt`](docs/llms.txt), and [`docs/llms-full.txt`](docs/llms-full.txt) auto-generated from `compiler/wonc/lexer/lexer.won` and all 59 `std/` modules with CI drift checking (`python3 tools/gen_ai_specs.py --check`).
- **4-Gate Verification (`won lib-verify`)**: Automated spec/compile/run, adversarial fuzzing, `wonc audit` security check, and performance gate returning machine-readable JSON.
- **Packages & C Interop**: `won pkg <init|list|update|verify|publish>` (`won.toml` / `won.lock`) and `won bindgen <header.h>` for deterministic C-to-WON FFI bindings.

## Flagship Applications (`examples/apps/`)

- **`wonsandbox` ([`examples/apps/wonsandbox/main.won`](examples/apps/wonsandbox/main.won))**: Hardware-sealed AI agent sandbox runner using `std::security::seal` (`SecretVault`, MPK/PKU, `mseal`, Landlock, seccomp) + TOML capability manifests.
- **`wonlogd` ([`examples/apps/wonlogd/main.won`](examples/apps/wonlogd/main.won))**: 100% zero-`unsafe` native structured log ingestion, level/regex filtering, and JSON summary engine.

## Native CLI Tools

WON ships **7 production zero-`unsafe` native utilities** in [`examples/tools/`](examples/tools/) (22–39 KB KATS binaries, differential-tested against GNU reference utilities and ASan/LSan/UBSan clean):

| Tool | Source | Description |
|---|---|---|
| **`wonwc`** | [`examples/tools/wonwc.won`](examples/tools/wonwc.won) | Multi-file `wc` clone (`-l`, `-w`, `-c`, running totals) |
| **`wongrep`** | [`examples/tools/wongrep.won`](examples/tools/wongrep.won) | `grep` clone (`-c`, `-n`, `-i`, `-v`, POSIX exit codes) |
| **`wonsha256`** | [`examples/tools/wonsha256.won`](examples/tools/wonsha256.won) | `sha256sum` clone with `-s <text>` and `--hmac <key> <file>` |
| **`woncsv`** | [`examples/tools/woncsv.won`](examples/tools/woncsv.won) | RFC 4180 CSV inspector (`summary`, `get`, numeric column `stats`) |
| **`wonvault`** | [`examples/tools/wonvault.won`](examples/tools/wonvault.won) | Silicon + Kernel Sealed HMAC-SHA256 signer & verifier (`--seal-caps`) |
| **`wonjq`** | [`examples/tools/wonjq.won`](examples/tools/wonjq.won) | JSON pretty-printer, minifier, and dot-path query tool |
| **`wonb64`** | [`examples/tools/wonb64.won`](examples/tools/wonb64.won) | Base64, Hex, URL, IEEE CRC-32, and CSPRNG UUID v4 utility |

---

## Zero-Copy Embedded Python

Embed CPython in-process and mutate WON heap buffers directly via CPython's Buffer Protocol (`PyMemoryView_FromMemory`) with zero IPC or serialization ([`examples/phase6_embedded_python/main.won`](examples/phase6_embedded_python/main.won)):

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
    println(f"python mutated sum = {total}")

    let _c = cpython::run("del v, won_tensor")
    let _f = cpython::finalize()
    vec::i64buf_free(&mut tensor)
    return 0
```

---

## Editor, IDE & OS File-System Integration

One shared native language server (`won lsp`) powers **7 editor ecosystems** plus native `.won` file recognition on **Linux** (Ubuntu/Debian/Fedora/Arch via freedesktop.org XDG MIME + hicolor icons) and **macOS** (Finder UTI + `.icns` + QuickLook):

- **VS Code / Cursor / VSCodium (`editors/vscode/`)**: Packaged `.vsix` (`editors/vscode/dist/kitilab.won-language-4.6.0.vsix`), `.won` File Icon Theme, snippets, build/run/`--seal-caps`/audit commands, and automatic `won lsp` toolchain detection.
- **Zed (`editors/zed/`)**: Official Rust WASM extension (`won lsp`), Tree-sitter queries (`highlights`, `indents`, `outline`, `brackets`), and build/seal tasks.
- **Neovim, Helix, Emacs, Sublime Text & JetBrains (`editors/{neovim,helix,emacs,sublime,jetbrains}/`)**: Ready-to-use syntax, build commands, `JetBrains Mono` color scheme, and `won lsp` wiring.
- **One-Command Auto-Setup**: Run `bash editors/install-editors.sh` (auto-detects installed editors) and `bash os-integration/install-os.sh` (Linux XDG MIME / macOS Finder UTI).

See [`docs/editors.md`](docs/editors.md) and [`docs/os-integration.md`](docs/os-integration.md) for details.

---

## Documentation & Community

- **Documentation Site**: [`https://kitilab.github.io/WON/`](https://kitilab.github.io/WON/)
- **Guides & Interactive Demos**: [`docs/getting-started.md`](docs/getting-started.md) · [`docs/playground.md`](docs/playground.md) · [`docs/ai-agent-cookbook.md`](docs/ai-agent-cookbook.md) · [`docs/examples.md`](docs/examples.md) · [`docs/editors.md`](docs/editors.md) · [`docs/os-integration.md`](docs/os-integration.md)
- **Language & Stdlib**: [`docs/language-spec/README.md`](docs/language-spec/README.md) · [`docs/stdlib.md`](docs/stdlib.md) · [`docs/stdlib-deep-dive.md`](docs/stdlib-deep-dive.md) · [`docs/registry.md`](docs/registry.md)
- **Compiler & Security**: [`docs/native-backend.md`](docs/native-backend.md) · [`docs/compiler-architecture.md`](docs/compiler-architecture.md) · [`docs/security-model.md`](docs/security-model.md) · [`docs/memory-model.md`](docs/memory-model.md)
- **Governance**: [`CONTRIBUTING.md`](CONTRIBUTING.md) · [`GOVERNANCE.md`](GOVERNANCE.md) · [`SECURITY.md`](SECURITY.md) · [`AGENTS.md`](AGENTS.md)
