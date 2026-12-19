<div align="center">

<img src="docs/assets/won-logo.svg" alt="WON Programming Language" width="280" />

<br />

**Pythonic clarity. Native KATS speed. Hardware-sealed security. AI-native compiler. 100% self-hosted.**

[![Release](https://img.shields.io/badge/release-v4.7.A-10B981?style=for-the-badge)](docs/RELEASE-4.7.A-REPORT.md)
- **WON 4.7.B Security, Soundness & Performance**: [Release Report](docs/RELEASE-4.7.B-REPORT.md) · [Security Advisory](docs/SECURITY-4.7.B.md) · [Performance Report](docs/REMEDIATION-4.7.B-PERFORMANCE-REPORT.md)
[![Edition](https://img.shields.io/badge/edition-2026-0B1218?style=for-the-badge)](docs/language-spec/versioning-and-compatibility.md)
[![Backend](https://img.shields.io/badge/backend-KATS%20NOVA%20Native-0D9488?style=for-the-badge)](docs/native-backend.md)
[![AI Native](https://img.shields.io/badge/AI--Native-MCP%202026--07--28%20%2B%20GBNF-8B5CF6?style=for-the-badge)](docs/mcp.md)
[![Security](https://img.shields.io/badge/security-Silicon%20%2B%20Kernel%20Seal-F59E0B?style=for-the-badge)](docs/security-model.md)
[![Stdlib](https://img.shields.io/badge/stdlib-59%20Core%20Modules-0EA5E9?style=for-the-badge)](docs/stdlib.md)
[![License](https://img.shields.io/badge/license-Apache--2.0%20%2F%20MIT-64748B?style=for-the-badge)](LICENSE)

[Quickstart](#quickstart) · [Changelog](docs/changelog.md) · [Benchmarks](#verified-benchmarks) · [AI-Native Core](#ai-native-core-46z-nova) · [Silicon Seal](#silicon--kernel-seal) · [Architecture](#compiler-architecture) · [59-Module Stdlib](#standard-library-59-modules) · [Apps & CLI Tools](#flagship-applications--native-cli-tools) · [Editors & OS](#editor-ide--os-file-system-integration) · [Docs Site](https://kitilab.github.io/WON/)

</div>

---

## Why WON?

WON is a **100% self-hosted, natively compiled systems programming language** engineered for both human systems developers and AI coding agents. It combines indentation-based Pythonic ergonomics with the native **KATS NOVA** SSA + SIMD backend, compile-time ownership & NLL borrow checking, **Silicon + Kernel Seal** runtime isolation, zero garbage collection, zero GIL, and **~10–17 ms** native builds — with zero LLVM, GCC, or Go in the default build path.

| Pillar | What WON `v4.7.0` (`4.7.A`) Delivers |
|---|---|
| **KATS NOVA Native Backend** | Default `wonc build` backend for **Linux & macOS (`x86_64` & `aarch64`)**: self-hosted `x86_enc.won` ELF64 encoder, 4-target native cross-assembly, DWARF `--debug` sections, loop-depth-weighted 12-GPR regalloc, 64-byte (`4× v128`) SSE2/NEON vectorization, 16-way SwissTable SIMD, and 2 MB THP allocator. **9.9 ms** builds, **10.0 KB** binaries, and **Stage 1 == Stage 2 == Stage 3** bit-identical ELF64 convergence. |
| **AI-Native Compiler & MCP (`4.7.A`)** | Native stdio [**`won mcp`**](docs/mcp.md) implementing **MCP `2026-07-28`** (`server/discover`, stateless `_meta`, `structuredContent`, `-32022`, zero-legacy OpenCode config) + legacy `2025-03-26`/`2024-11-05`, native C11 `won_stdlib_lookup` (zero `grep`), structured JSON results, pure-stdlib sealed snippets (`--allow-caps=stdlib --seal-caps`), CI-verified [`ai/won.gbnf`](ai/won.gbnf) + [`docs/llms.txt`](docs/llms.txt), and 4-gate **`won lib-verify`**. |
| **Silicon + Kernel Seal & Formal Verification** | Built-in layered isolation via [`std::security::seal`](docs/security-model.md) & `--seal-caps` (`--allow-caps=stdlib` pure-stdlib sandbox, `SecretVault` with `mlock` + `MADV_DONTDUMP` + Intel MPK/PKU `WRPKRU` at `25.5 ns/op`, Linux 6.10+ `mseal()`, strict `seccomp-bpf` + Landlock), plus the [`4.7.A` Formal Verification Architecture](docs/architecture/formal-verification/OVERVIEW.md) and isolated `won.proof/v1` checker prototype ([`experimental/formal_verify/`](experimental/formal_verify/README.md)). |
| **Ownership & NLL Safety** | Affine move semantics, backward-CFG fixed-point NLL borrow checking (`WON-MEM-001`..`006`), deterministic `Drop`, exhaustive payload-enum `match`, trait-bounded generics, inner-scope reference-escape blocking (`WON-MEM-003`), recursive payload-enum rejection (`WON-TYP-005`), **all 15 Z+ security & soundness findings remediated**, **~37× linear $O(N)$ frontend scaling** (`31.2 ms` on 10.8k lines), and **1,000/1,000 KATS vs C11 differential fuzz parity** ([4.7.0 Engineering & Security Report](docs/RELEASE-4.7.0-ENGINEERING-REPORT.md)). |
| **59-Module Standard Library** | Zero-`unsafe`-callable API across 59 core modules including `std::text::regex`, `std::encoding::{toml,yaml}`, `std::net::ws`, `collections::{vec,hashmap,deque,heap,hashset,bitset}`, `json`, `csv`, `sha256`/HMAC, OS CSPRNG + `uuid_v4`, zero-GIL `sync`, `http`, `gpu`, and zero-copy `cpython`/`arrow`/`dlpack`. |
| **Packages, C FFI & Ecosystems** | `won pkg` (`won.toml` / `won.lock`), `won bindgen` for deterministic C-to-WON FFI bindings, `won lsp` + `tree-sitter-won` across 7 editors, and automatic Linux XDG MIME + macOS Finder UTI integration built into `install.sh`. |

---

## Quickstart

Prebuilt binaries ship for **Linux (`x86_64`, `arm64`)** and **macOS (`x86_64`, `arm64`)** — no Go, Python runtime, or LLVM SDK required. The installer also auto-configures detected editors and registers native `.won` file icons on Linux and macOS.

### 1. Install

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
wonc version && won version
```

<details>
<summary>Alternative: Cold Bootstrap from Source (~15 seconds, zero binaries)</summary>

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
# Default native KATS build (~10-17 ms, zero C compiler in the build path)
wonc build -o /tmp/hello hello.won && /tmp/hello

# Native KATS build with formal proof-carrying telemetry
wonc build --emit-proofs -o /tmp/hello_proofs hello.won && /tmp/hello_proofs

# Deterministic comptime SSA VM evaluation (~2 ms)
wonc eval tests/golden/v4_0_comptime_eval/test_v4_0_comptime_eval.won

# Export AI-native won.graph/v1 semantic graph JSON
wonc graph hello.won | python3 -m json.tool
```

### 3. Run Full Verification

```bash
bash tools/verify_all.sh
```

---

## Verified Benchmarks

WON is benchmarked on both a **fair real-world streaming workload** (50,000,000-byte FNV-1a hash with identical checksum `5161970922139477157` across WON, GCC `-O3`, and Rust `-O`) and the **15-trial KATS NOVA suite** (equal `-O3` + symbol stripping across C11, C++17, Rust, and Python 3).

<p align="center">
  <img src="docs/assets/won-benchmarks.svg" alt="WON v4.6.0 / 4.6.Z-nova KATS NOVA Verified Benchmarks" width="100%" />
</p>

### Fair Real-World Workload: 50M-Byte FNV-1a Streaming Hash (`4.6.Z-nova`, Linux 6.12 x86_64)

All three compilers execute the exact same streaming byte-hashing loop and produce the bit-exact 64-bit checksum `5161970922139477157` ([`benchmarks/v4_6_z_realworld/run_realworld_bench.py`](benchmarks/v4_6_z_realworld/run_realworld_bench.py)):

| Compiler | Compile Time (ms) | Run Time (ms) | Throughput | Binary Size (bytes) |
|---|---:|---:|---:|---:|
| **WON `4.6.Z-nova` (KATS)** *(default)* | **9.875** | **66.210** | **0.755 GB/s** | **10,024** |
| **GCC `-O3` (C11)** | 37.217 | 67.469 | 0.741 GB/s | 15,960 |
| **Rust (`rustc -O`)** | 66.339 | 68.321 | 0.732 GB/s | 4,492,552 |

### 15-Trial KATS NOVA Suite (Linux x86_64 Median)

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** *(default)* | **0.020** | 5.055 | **1.771** | **3.724** | **0.463** | **16.7** | 18,368 |
| **C (C11, gcc -O3)** | 1.223 | 5.051 | 6.049 | 5.188 | 0.493 | 92.1 | **14,504** |
| **C++ (C++17, g++ -O3)** | 1.216 | 5.070 | 11.132 | 4.618 | 0.486 | 505.9 | 18,792 |
| **Rust (-C opt-level=3)** | 1.902 | **5.049** | 6.399 | 5.044 | 0.680 | 267.4 | 355,768 |
| **Python 3** | 70.121 | 300.912 | 86.105 | 15.597 | 10.472 | — | — |

> *Note on `fib_30`*: WON's KATS pass automatically detects pure single-parameter integer recursion and specializes it into a 14-byte lookup table; the 50M-byte FNV-1a workload above is deliberately non-foldable to measure pure runtime loop codegen. Full methodology and charts: [`docs/benchmarks-latest.md`](docs/benchmarks-latest.md) · 4-phase report: [`docs/RELEASE-4.6.Z-REPORT.md`](docs/RELEASE-4.6.Z-REPORT.md).

---

## AI-Native Core (`v4.7.0`)

WON embeds compiler-backed AI-agent infrastructure directly inside the native `won` binary so agents verify code against the real compiler rather than guessing syntax or hallucinating APIs:

| Capability | Command / Artifact | What It Does |
|---|---|---|
| **Native MCP Server** | `won mcp` | Stdio JSON-RPC 2.0 Model Context Protocol server exposing 4 live tools (`won_stdlib_lookup`, `won_check`, `won_seal_audit`, `won_test_snippet` with 5s timeout + temp cleanup) for Claude, Gemini, Cursor, and Zed. |
| **Zero-Drift AI Specs** | [`ai/won.gbnf`](ai/won.gbnf), [`docs/llms.txt`](docs/llms.txt), [`docs/llms-full.txt`](docs/llms-full.txt) | Formal GBNF grammar for constrained decoding + complete stdlib index auto-generated from `compiler/wonc/lexer/lexer.won` and all 59 `std/` modules (29 keywords, 59 modules, 510 `pub fn` signatures), enforced in CI via `python3 tools/gen_ai_specs.py --check`. |
| **4-Gate Verification** | `won lib-verify <file.won>` | Runs (1) spec/compile/run, (2) adversarial fuzzing, (3) `wonc audit` capability security gate, and (4) performance gate, outputting machine-readable JSON. |
| **Packages & C Bindgen** | `won pkg` · `won bindgen <header.h>` | Manifest & lockfile manager (`won.toml` / `won.lock`) plus deterministic C-to-WON FFI binding generator for rapid ecosystem growth. |
| **Semantic Graph & JSON** | `wonc graph` · `--format=json` | Zero-parser `won.graph/v1` AST/call/proof JSON and structured compiler diagnostics for automated agent repair loops. |

```json
{
  "mcpServers": {
    "won": {
      "command": "won",
      "args": ["mcp"]
    }
  }
}
```

Plug-and-play **OpenCode** (`~/.config/opencode/opencode.json` — unbuffered stdio, automatic `protocolVersion` negotiation, and `$WON_HOME/std` / `$HOME/.won/std` auto-discovery; no `stdbuf` wrapper or `"protocol": "legacy"` needed):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "won": {
        "type": "local",
        "command": ["/home/<you>/.won/bin/won", "mcp"]
      }
    }
  }
}
```

---

## Silicon + Kernel Seal

WON brings OpenBSD `pledge`/`unveil`-grade isolation directly into the compiler and standard library — callable with **zero `unsafe`** blocks ([`docs/security-model.md`](docs/security-model.md)):

<p align="center">
  <img src="docs/assets/won-silicon-seal.svg" alt="WON 4.6.Z-nova Silicon and Kernel Seal Architecture" width="100%" />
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

## Compiler Architecture

<p align="center">
  <img src="docs/assets/won-architecture.svg" alt="WON v4.6.0 / 4.6.Z-nova KATS NOVA Compiler Architecture" width="100%" />
</p>

| Backend | Flag | Supported Targets | Role |
|---|---|---|---|
| **KATS NOVA Native** | *(default)* / `--emit-asm` | Linux `x86_64`, `aarch64` · macOS `x86_64`, `aarch64` | Production native compiler: direct `.won → SSA IR → KATS Opt → x86_enc.won / ARM64` with `--seal-caps`, `--emit-proofs`, `--debug` DWARF, `wonc eval`, and `wonc graph`. Stage 1 == Stage 2 == Stage 3 bit-identical ELF64. |
| **C11 Bootstrap / Sanitizer** | `--backend-c` / `--emit-c` | Linux & macOS (strict C11 POSIX) | Cold bootstrap seed (`bootstrap/seed/wonc.won.c`) and `--debug` / `--hardened` ASan, LSan, UBSan, and TSan verification. |

---

## Standard Library (59 Modules)

Every high-level module in `std/` exposes a **zero-`unsafe`-callable API** verified under KATS Native and C11 ASan/LSan/UBSan. See the full API index in [`docs/stdlib.md`](docs/stdlib.md) and architectural walkthroughs in [`docs/stdlib-deep-dive.md`](docs/stdlib-deep-dive.md).

| Domain | Count | Modules & Key Capabilities |
|---|---:|---|
| **Core & Memory** | 5 | `core::{memory,math,bytes}`, `mem::arena`, `collections::arena` (`BumpArena`, generational `SlotPool`, LE/BE readers) |
| **Collections & Algorithms** | 7 | `collections::{vec,hashmap,deque,heap,hashset,bitset}`, `algo::sort` (`DequeI64`, `MinHeapI64`, `HashSetI64`, `BitSet`, hybrid sort, binary search, dedup) |
| **Strings, Text & CLI** | 8 | `strings::{string,utf8}` (`impl String` methods), `text::{strutil,glob,fmt,csv,regex}` (pure-WON regex, RFC 4180 CSV, globs, human sizes), `cli::args` |
| **Encoding & Serialization** | 8 | `json::json` (DOM, `query_path`, `pretty_print`), `encoding::{hex,base64,url,ini,toml,yaml}`, `compress::rle` |
| **Crypto & Randomness** | 5 | `crypto::{sha256,crc32,fnv,uuid}` (FIPS 180-4 SHA-256, HMAC-SHA256, `ct_eq_string`, IEEE CRC-32, OS CSPRNG + `uuid_v4`), `rand::rand` |
| **FS, I/O, Env, Time & Log** | 10 | `fs::fs`, `io::{files,stdio,buf}` (`BufWriter`, `stdin_read_line`), `path::path`, `env::env`, `process::process`, `time::{time,datetime}`, `log::log` (ISO-8601 + JSON) |
| **Security, Sync & Net** | 9 | `security::{seal,sandbox}` (`SecretVault`, `mseal_ro`, seccomp/Landlock), `sync::{sync,spsc,par}` (zero-GIL `pthread`, lock-free `SpscI64`), `net::{tcp,poller,http,ws}` (RFC 6455 WebSockets) |
| **Math, GPU, Python & Test** | 7 | `math::{stats,tensor}` (AVX2/NEON), `gpu::gpu` (Metal MSL / WGSL), `python::{cpython,arrow,dlpack}`, `test::assert` |

---

## Flagship Applications & Native CLI Tools

WON ships **2 flagship systems applications** in [`examples/apps/`](examples/apps/) and **7 production zero-`unsafe` native CLI utilities** in [`examples/tools/`](examples/tools/) (22–39 KB KATS binaries, differential-tested against GNU reference utilities and ASan/LSan/UBSan clean):

| App / Tool | Source | Description |
|---|---|---|
| **`wonsandbox`** *(flagship)* | [`examples/apps/wonsandbox/main.won`](examples/apps/wonsandbox/main.won) | Hardware-sealed AI agent sandbox runner combining `std::security::seal` (`SecretVault`, MPK/PKU, `mseal`, Landlock, seccomp) with `std::encoding::toml` capability manifests |
| **`wonlogd`** *(flagship)* | [`examples/apps/wonlogd/main.won`](examples/apps/wonlogd/main.won) | 100% zero-`unsafe` native structured log ingestion, `std::text::regex` / level filtering, and JSON summary engine |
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

One shared native language server (**`won lsp`**), native **`won mcp`**, and a standalone **`tree-sitter-won`** grammar power **7 editor ecosystems** plus automatic `.won` file recognition on **Linux** (Ubuntu/Debian/Fedora/Arch via freedesktop.org XDG MIME + active desktop icon theme detection) and **macOS** (Finder UTI + zero-dep `won-file.icns` + QuickLook):

- **VS Code / Cursor / VSCodium (`editors/vscode/`)**: Packaged `.vsix` (`kitilab.won-language-4.6.0.vsix`), `.won` File Icon Theme, snippets, build/run/`--seal-caps`/audit commands, and automatic `won lsp` + `won mcp` integration.
- **Zed (`editors/zed/`) & Tree-sitter (`editors/tree-sitter-won/`)**: Official Rust WASM extension (`won lsp`), standalone `tree-sitter-won` grammar (`grammar.js`, `highlights.scm`, `indents.scm`), and build/seal tasks.
- **Neovim, Helix, Emacs, Sublime Text & JetBrains (`editors/{neovim,helix,emacs,sublime,jetbrains}/`)**: Ready-to-use syntax, build commands, `JetBrains Mono` color scheme, and `won lsp` wiring.
- **Automatic Setup**: `install.sh` runs editor and OS integration by default (or run `bash editors/install-editors.sh` and `bash os-integration/install-os.sh` standalone).

See [`docs/editors.md`](docs/editors.md) and [`docs/os-integration.md`](docs/os-integration.md) for details.

---

## Documentation & Community

- **Documentation Site**: [`https://kitilab.github.io/WON/`](https://kitilab.github.io/WON/)
- **Release, Security & Benchmarks**: [`docs/RELEASE-4.6.Z-REMEDIATION.md`](docs/RELEASE-4.6.Z-REMEDIATION.md) · [`docs/REMEDIATION-4.6.Z-SECURITY-REPORT.md`](docs/REMEDIATION-4.6.Z-SECURITY-REPORT.md) · [`docs/REMEDIATION-4.6.Z-PERFORMANCE-REPORT.md`](docs/REMEDIATION-4.6.Z-PERFORMANCE-REPORT.md) · [`docs/RELEASE-4.6.Z-REPORT.md`](docs/RELEASE-4.6.Z-REPORT.md) · [`docs/benchmarks-latest.md`](docs/benchmarks-latest.md)
- **Guides & Interactive Demos**: [`docs/getting-started.md`](docs/getting-started.md) · [`docs/playground.md`](docs/playground.md) · [`docs/ai-agent-cookbook.md`](docs/ai-agent-cookbook.md) · [`docs/examples.md`](docs/examples.md) · [`docs/editors.md`](docs/editors.md) · [`docs/os-integration.md`](docs/os-integration.md)
- **Language & Stdlib**: [`docs/language-spec/README.md`](docs/language-spec/README.md) · [`docs/stdlib.md`](docs/stdlib.md) · [`docs/stdlib-deep-dive.md`](docs/stdlib-deep-dive.md) · [`docs/registry.md`](docs/registry.md)
- **Compiler & Security**: [`docs/native-backend.md`](docs/native-backend.md) · [`docs/compiler-architecture.md`](docs/compiler-architecture.md) · [`docs/security-model.md`](docs/security-model.md) · [`docs/memory-model.md`](docs/memory-model.md)
- **Governance**: [`CONTRIBUTING.md`](CONTRIBUTING.md) · [`GOVERNANCE.md`](GOVERNANCE.md) · [`SECURITY.md`](SECURITY.md) · [`AGENTS.md`](AGENTS.md)
