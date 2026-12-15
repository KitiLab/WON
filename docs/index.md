<div class="won-hero" markdown="1">

![WON Programming Language Logo](assets/won-logo.svg)

**Pythonic clarity. C-class native speed. Zero garbage collector. Zero GIL. Zero-IPC embedded Python.**

</div>

WON (`v3.0.0`, Edition 2026) is a **100% self-hosted, Go-free systems programming language** that compiles `.won` source through a verified Typed IR (TIR) to portable **C11** (`--backend=c11`), direct **LLVM IR** with borrow-checker `noalias` hints (`--backend=llvm`), or fast **QBE IL** (`--backend=qbe`) native binaries.

## One-Line Install

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
```

Verify your toolchain with:

```bash
won version
won doctor
```

## 30-Second Taste of WON (`v3.0.0`)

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
    println(f"Hello from WON v3.0! area={o.unwrap()}")
    return 0
```

Compile and run with C11, LLVM IR, or QBE:

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
wonc build --backend=llvm --release -o /tmp/hello_llvm hello.won
wonc build --emit-qbe -o /tmp/hello hello.won
```

## Fair Verified Benchmarks (`v3.0.0`)

![WON v3.0 Fair Benchmarks](assets/won-benchmarks.svg)

See the full 7-language report and multi-core HPC suite on the [Live Benchmarks](benchmarks-latest.md) page.

## Architecture

![WON Self-Hosted Compiler Architecture](assets/won-architecture.svg)

## Where to Go Next

- **[Language Specification](language-spec/README.md)** — syntax, types, ownership/NLL, `match`, generics, traits, and `unsafe`/FFI
- **[Standard Library (`std/`)](stdlib.md)** — `Vec`, `HashMap`, `Arena`, `SpscI64`, AVX2/NEON SIMD `tensor`, `Mutex`/`Scope`, `Poller`, embedded CPython, Arrow & DLPack v1.0
- **[Sparse Registry & Editor LSP](registry.md)** — `won publish`, `won add <pkg>@^1.0`, `won update`, live `won lsp`, and VS Code extension
- **[CLI & AI Agent Tooling](toolchain/CLI-AND-TOOLCHAIN.md)** — `won check --format=json`, `won query`, `won fix`, `won explain`, and [WON AI Guide](ai/WON-AI-GUIDE.md)
- **[Compiler & Bootstrap](compiler-architecture.md)** — cold C11 seed bootstrap and Stage 2 == Stage 3 convergence
- **[Architecture Decision Records](decisions/ADR-001-c-codegen-backend.md)** — ADR-001 through ADR-012
