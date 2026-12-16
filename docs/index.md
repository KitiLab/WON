# WON 3.1.0 Documentation

<p class="won-meta-line">
  Edition 2026 · Self-hosted C11 compiler (Go-free bootstrap) · License: Apache-2.0 / MIT · <a href="https://github.com/KitiLab/WON">GitHub Repository</a>
</p>

WON is a statically typed, natively compiled systems programming language with indentation-based syntax, compile-time ownership and NLL borrow checking, zero garbage collection, and zero GIL. The compiler (`wonc`) is 100% self-hosted and cold-bootstraps from a single plain-text C11 seed using `clang` or `gcc`.

## Parts of the Documentation

<div class="won-doc-index" markdown="1">
  <div class="won-doc-index-item" markdown="1">
  [Language Specification](language-spec/README.md)
  Grammar, type system, ownership and NLL borrowing, error handling, `match`, generics, traits, and `unsafe` FFI.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Standard Library Reference (`std/`)](stdlib.md)
  `Vec`, aligned 64-bit `HashMap`, `Arena`, `Mutex`/`Scope`, `SpscI64`, SIMD `tensor`, `Poller`, and embedded CPython.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [CLI & Toolchain Guide](toolchain/CLI-AND-TOOLCHAIN.md)
  Native `won` CLI, JSON diagnostics, `won check`, `won query`, `won fix`, `won explain`, and formatting.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Sparse Registry & Editor LSP](registry.md)
  Package manifests, `won publish`, `won add`, `won update`, `won lsp`, and the VS Code extension.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Compiler & Bootstrap Architecture](compiler-architecture.md)
  Typed IR (TIR), C11 codegen, cold C11 seed bootstrap, Stage 2 == Stage 3 convergence, and Go retirement.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Benchmarks & Methodology](benchmarks-latest.md)
  15-trial fair comparisons against C11, C++17, Rust, and Python 3, plus the multi-core HPC suite.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Memory & Security Models](memory-model.md)
  Affine ownership, call-move disarm, static capability auditing (`WON-CAP-001`), and process hardening.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Architecture Decision Records](decisions/ADR-001-c-codegen-backend.md)
  ADR-001 through ADR-012 documenting design rationales across the compiler, runtime, and ABI.
  </div>
</div>

## Installing WON

WON requires only a C11 compiler (`clang` or `gcc`). No Go or Python runtime is required.

=== "Installer Script"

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

## Minimal Example

Save the following as `hello.won`:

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
    println(f"Hello from WON 3.1.0! area={o.unwrap()}")
    return 0
```

Compile and run with the default C11 backend:

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
```

## Compiler Backends

| Backend | Flag | Status | Supported Scope |
|---|---|---|---|
| C11 | `--backend=c11` (default) | Production | Full Edition 2026 language, `std/`, C FFI, NLL + `Drop`, Linux x86_64/ARM64, macOS ARM64/x86_64, WASI (`--target=wasm32-wasi`). |
| LLVM IR | `--backend=llvm` / `--emit-llvm` | Experimental | Scalar `i64`, functions, control flow, and `&mut T` (`noalias`). Unsupported constructs fail with `WON-BE-001`. |
| QBE IL | `--backend=qbe` / `--emit-qbe` | Experimental | Scalar `i64`, functions, and control flow. Unsupported constructs fail with `WON-BE-001`. |

## Architecture

![WON v3.1.0 Self-Hosted Compiler Architecture](assets/won-architecture.svg)

## Fair Benchmarks (v3.1.0)

![WON v3.1.0 Fair Benchmarks](assets/won-benchmarks.svg)

Full tables, checksums, and reproduction commands are on the [Benchmarks](benchmarks-latest.md) page.

## Localized Quickstart Overviews

The full technical specification is maintained in English. Localized quickstart and documentation indexes are available in:
[简体中文](zh/index.md) · [한국어](ko/index.md) · [日本語](ja/index.md) · [Español](es/index.md) · [Français](fr/index.md) · [Deutsch](de/index.md).
