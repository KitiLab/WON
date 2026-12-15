<div class="won-hero" markdown="1">

![WON Programming Language Logo](assets/won-logo.svg)

**Pythonic clarity. C-class native speed. Zero garbage collector. Zero GIL. Zero-IPC embedded Python.**

</div>

WON (`v2.6.0`, Edition 2026) is a **100% self-hosted, Go-free systems programming language** that compiles `.won` source through a verified Typed IR (TIR) to portable C11 and native binaries.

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

## 30-Second Taste of WON (`v2.6.0`)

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
    println(f"Hello from WON v2.6! area={o.unwrap()}")
    return 0
```

Compile and run:

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
```

## Meet Wontis

<div class="won-mascot-card" markdown="1">
<div class="won-mascot-card__art" markdown="1">

![Wontis — Official WON Mascot](assets/wontis.png)

</div>
<div class="won-mascot-card__body" markdown="1">

### Wontis — The Official WON Mascot

**Wontis** (*WON + Mantis*) embodies the WON compiler: intelligent, calculating, precise, and slightly intimidating—clad in emerald green and obsidian with sharp angular anatomy.

[Explore the Brand & Mascot Guidelines →](brand.md)

</div>
</div>

## Fair Verified Benchmarks (`v2.6.0`)

![WON v2.6 Fair Benchmarks](assets/won-benchmarks.svg)

See the full 7-language report and multi-core HPC suite on the [Live Benchmarks](benchmarks-latest.md) page.

## Architecture

![WON Self-Hosted Compiler Architecture](assets/won-architecture.svg)

## Where to Go Next

- **[Language Specification](language-spec/README.md)** — syntax, types, ownership/NLL, `match`, generics, traits, and `unsafe`/FFI
- **[Standard Library (`std/`)](stdlib.md)** — `Vec`, `HashMap`, `Arena`, `SpscI64`, `Mutex`/`Scope`, `Poller`, embedded CPython, Arrow & DLPack v1.0
- **[CLI & AI Agent Tooling](toolchain/CLI-AND-TOOLCHAIN.md)** — `won check --format=json`, `won query`, `won fix`, `won explain`, `won lsp`, and [WON AI Guide](ai/WON-AI-GUIDE.md)
- **[Compiler & Bootstrap](compiler-architecture.md)** — cold C11 seed bootstrap and Stage 2 == Stage 3 convergence
- **[Brand & Mascot](brand.md)** — official WON vector logos, color palette, and Wontis mascot profile
- **[Architecture Decision Records](decisions/ADR-001-c-codegen-backend.md)** — ADR-001 through ADR-012
