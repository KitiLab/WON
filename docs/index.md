---
hide:
  - navigation
---

<div class="won-hero" markdown="1">

![WON Programming Language Logo](assets/won-logo.svg)

**Pythonic clarity. C11-class native speed. Zero garbage collector. Zero GIL. 100% self-hosted.**

<div class="won-hero-meta">
  <span class="won-pill">v3.1.0 · Edition 2026</span>
  <span class="won-pill">100% Go-Free Bootstrap</span>
  <span class="won-pill">14.5 KB Stripped Binaries</span>
  <span class="won-pill">ASan + UBSan + TSan Verified</span>
</div>

<div class="won-hero-actions" markdown="1">
[Get Started](#quickstart){ .won-btn .won-btn-primary }
[Language Spec](language-spec/README.md){ .won-btn .won-btn-secondary }
[Benchmarks](benchmarks-latest.md){ .won-btn .won-btn-secondary }
</div>

</div>

<div class="won-grid">
  <div class="won-card">
    <h3>C11-Class Native Speed</h3>
    <p>Compiles through verified Typed IR (TIR) to <code>restrict</code>-annotated C11—matching C11 on recursive &amp; loop workloads with <strong>0.44 ms</strong> startup and <strong>126 ms</strong> release builds.</p>
  </div>
  <div class="won-card">
    <h3>Compile-Time Ownership</h3>
    <p>Affine moves, backward-CFG fixed-point NLL borrow checking, call-move disarm, deterministic LHS drop-before-overwrite, and exhaustive payload-enum <code>match</code>.</p>
  </div>
  <div class="won-card">
    <h3>100% Self-Hosted</h3>
    <p>Cold-bootstraps in ~15 seconds from a single plain-text C11 seed with zero Go and zero checked-in binaries; Stage 2 and Stage 3 converge bit-for-bit.</p>
  </div>
  <div class="won-card">
    <h3>Zero-GIL Concurrency &amp; SIMD</h3>
    <p>Structured <code>pthread</code> scopes, <code>Mutex[T]</code>, lock-free <code>SpscI64</code> (0 TSan races), and AVX2/NEON SIMD tensor kernels including 32×32 tiled <code>matmul_f64</code>.</p>
  </div>
  <div class="won-card">
    <h3>In-Process Embedded Python</h3>
    <p>Embed CPython directly inside native WON binaries with <code>PyMemoryView</code> buffer sharing plus Arrow and DLPack C-ABI adapters.</p>
  </div>
  <div class="won-card">
    <h3>AI-Native Toolchain</h3>
    <p>Zero-Python native <code>won</code> CLI with structured JSON diagnostics, <code>won query</code>, <code>won fix</code>, <code>won explain</code>, sparse registry, and VS Code extension.</p>
  </div>
</div>

## Quickstart

WON requires **only a standard C11 compiler (`clang` or `gcc`)**—no Go, no Python runtime dependency, and no LLVM SDK download.

=== "One-Line Install"

    ```bash
    curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
    export PATH="$HOME/.won/bin:$PATH"
    won version && won doctor
    ```

=== "Cold Bootstrap from Source"

    ```bash
    git clone https://github.com/KitiLab/WON.git && cd WON
    sh install.sh --verify
    export PATH="$HOME/.won/bin:$PATH"
    ```

## 30-Second Taste of WON (`v3.1.0`)

```python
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
    let o: Option[i64] = Option::Some(area(Shape::Rect(6, 7)))
    println(f"Hello from WON v3.1! area={o.unwrap()}")
    return 0
```

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
```

## Compiler Backends

| Backend | Flag | Status | Scope |
|---|---|---|---|
| **C11** | `--backend=c11` *(default)* | <span class="won-status-prod">Production</span> | Full Edition 2026 language, `std/`, C FFI, NLL + `Drop`, Linux x86_64/ARM64, macOS ARM64/x86_64, WASI (`--target=wasm32-wasi`). |
| **LLVM IR** | `--backend=llvm` / `--emit-llvm` | <span class="won-status-exp">Experimental</span> | Scalar `i64` / function / control-flow / reference subset (`noalias` on `&mut T`); unsupported nodes fail fast with `WON-BE-001`. |
| **QBE IL** | `--backend=qbe` / `--emit-qbe` | <span class="won-status-exp">Experimental</span> | Scalar `i64` / function / control-flow subset; unsupported nodes fail fast with `WON-BE-001`. |

## Fair Verified Benchmarks (`v3.1.0`)

![WON v3.1.0 Fair Benchmarks](assets/won-benchmarks.svg)

See the complete multi-language tables, methodology, and multi-core HPC suite on the [Live Benchmarks](benchmarks-latest.md) page.

## Architecture

![WON Self-Hosted Compiler Architecture](assets/won-architecture.svg)

## Explore the Documentation

<div class="won-grid" markdown="1">
  <div class="won-card" markdown="1">
  ### [Language Specification](language-spec/README.md)
  Indentation grammar, type system, NLL ownership & borrowing, exhaustive `match`, generics, traits, and `unsafe` FFI.
  </div>
  <div class="won-card" markdown="1">
  ### [Standard Library (`std/`)](stdlib.md)
  `Vec`, aligned 64-bit `HashMap`, `Arena`, `SpscI64`, AVX2/NEON SIMD `tensor`, `Poller`, and embedded CPython.
  </div>
  <div class="won-card" markdown="1">
  ### [Sparse Registry & LSP](registry.md)
  Package publishing, SemVer resolution, `won lsp`, and the VS Code extension.
  </div>
  <div class="won-card" markdown="1">
  ### [CLI & AI Tooling](toolchain/CLI-AND-TOOLCHAIN.md)
  `won check --format=json`, `won query`, `won fix`, `won explain`, and the [WON AI Guide](ai/WON-AI-GUIDE.md).
  </div>
  <div class="won-card" markdown="1">
  ### [Compiler & Bootstrap](compiler-architecture.md)
  Cold C11 seed bootstrap, Stage 2 == Stage 3 convergence, and Go retirement record.
  </div>
  <div class="won-card" markdown="1">
  ### [Architecture Decisions](decisions/ADR-001-c-codegen-backend.md)
  ADR-001 through ADR-012 documenting every core design trade-off in WON.
  </div>
</div>
