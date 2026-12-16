# WON 3.3.0 Documentation

<p class="won-meta-line">
  Edition 2026 · 100% Self-Hosted (C11 + Native x86_64) · Go-Free Bootstrap · Apache-2.0 / MIT · <a href="https://github.com/KitiLab/WON">GitHub</a>
</p>

WON is a statically typed, natively compiled systems programming language with indentation-based syntax, compile-time ownership and NLL borrow checking, zero garbage collection, and zero GIL. The compiler (`wonc`) is 100% self-hosted, ships both a portable **C11 backend** and a direct **self-hosted Native `x86_64` backend** (`--backend=native`), and cold-bootstraps from a single plain-text C11 seed using `clang` or `gcc`.

## Documentation Index

<div class="won-doc-index" markdown="1">
  <div class="won-doc-index-item" markdown="1">
  [Getting Started](getting-started.md)
  Install WON, compile your first program with C11 or `--backend=native`, scaffold projects with `won.toml`, and run tests.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Language Specification](language-spec/README.md)
  Formal syntax, types, affine ownership and NLL borrowing, `match`, generics, traits, and `unsafe` FFI.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Standard Library (`std/`)](stdlib.md)
  `Vec`, aligned 64-bit `HashMap`, `Arena`, `Mutex`/`Scope`, `SpscI64`, SIMD `tensor`, portable GPU, and `Poller`.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Embedded Python & Interop](embedded-python.md)
  In-process CPython embedding via `PyMemoryView`, plus Apache Arrow and DLPack C-ABI adapters.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [CLI & Toolchain](toolchain/CLI-AND-TOOLCHAIN.md)
  Native `won` CLI, JSON diagnostics, `won check`, `won query`, `won fix`, `won explain`, and `won fmt`.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Package Registry & LSP](registry.md)
  Sparse registry (`won publish`, `won add`, `won update`), semantic `won lsp`, and the VS Code extension.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Compiler & Bootstrap](compiler-architecture.md)
  Typed IR (TIR), dual C11 + Native `x86_64` / `aarch64` codegen, cold C11 seed bootstrap, Stage 2 == Stage 3 convergence, and ADRs.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Native `x86_64` Backend](native-backend.md)
  Self-hosted SSA IR, 15 optimization passes, linear-scan regalloc, Mach-O/ELF emitter, and bit-identical native self-hosting.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Benchmarks (v3.3)](benchmarks-latest.md)
  15-trial fair benchmarks for WON C11 and WON Native `x86_64` vs. C11, C++17, Rust, and Python 3, plus the multi-core HPC suite.
  </div>
</div>

## Quick Install

WON requires only a C11 compiler (`clang` or `gcc`):

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
won version && won doctor
```

For source bootstrap and a complete walkthrough, see the [Getting Started Tutorial](getting-started.md).

## Compiler Backends

| Backend | Flag | Status | Supported Scope |
|---|---|---|---|
| **C11** | `--backend=c11` *(default)* | **Production** | Full Edition 2026 language, `std/`, C FFI, NLL + `Drop`, Linux x86_64/ARM64, macOS ARM64/x86_64, WASI (`--target=wasm32-wasi`). |
| **Native `x86_64`** | `--backend=native` / `--emit-asm` | **Self-Hosted (Passes 1–17)** | Direct SSA IR + 15-pass optimizer + linear-scan regalloc + Mach-O/ELF `x86_64` emitter ([details](native-backend.md)). **29/29** golden tests, fixed-width wrapping parity with C11, ~5× faster builds, and bit-identical Stage 2 == Stage 3 self-hosting. |
| **LLVM IR** | `--backend=llvm` / `--emit-llvm` | **Experimental** | Scalar `i64`, functions, control flow, and `&mut T` (`noalias`). Unsupported constructs fail with `WON-BE-001`. |
| **QBE IL** | `--backend=qbe` / `--emit-qbe` | **Experimental** | Scalar `i64`, functions, and control flow. Unsupported constructs fail with `WON-BE-001`. |

## Architecture

![WON v3.3.0 Self-Hosted Compiler & Native Backend Architecture](assets/won-architecture.svg)

## Fair Benchmarks (v3.3.0)

![WON v3.3.0 Fair Benchmarks](assets/won-benchmarks.svg)

Full tables, checksums, and reproduction commands are on the [Benchmarks](benchmarks-latest.md) page.
