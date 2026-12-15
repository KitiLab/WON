<div class="won-hero" markdown="1">

![WON Programming Language Logo](../assets/won-logo.svg)

**Python-artige Klarheit. Native C-Geschwindigkeit. Kein GC. Kein GIL. Eingebettetes Python ohne IPC.**

</div>

WON (`v3.0.0`, Edition 2026) ist eine **zu 100 % selbstgehostete, Go-freie Systemprogrammiersprache**, die `.won`-Quellcode über eine verifizierte Typed IR (TIR) in portables **C11** (`--backend=c11`), direktes **LLVM IR** mit `noalias`-Hinweisen des Borrow Checkers (`--backend=llvm`) oder schnelle **QBE IL**-Native-Binaries (`--backend=qbe`) kompiliert.

## Einzeiler-Installation

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
```

Toolchain überprüfen:

```bash
won version
won doctor
```

## 30-Sekunden-Überblick (`v3.0.0`)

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

Mit C11, LLVM IR oder QBE bauen und ausführen:

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
wonc build --backend=llvm --release -o /tmp/hello_llvm hello.won
wonc build --emit-qbe -o /tmp/hello hello.won
```

## Verifizierte Benchmarks (`v3.0.0`)

![WON v3.0 Fair Benchmarks](../assets/won-benchmarks.svg)

Den vollständigen 7-Sprachen-Bericht sowie die Multi-Core-HPC-Suite findest du auf der Seite [Live-Benchmarks](../benchmarks-latest.md).

## Architektur

![WON Self-Hosted Compiler Architecture](../assets/won-architecture.svg)

## Weiterführende Links

- **[Sprachspezifikation](../language-spec/README.md)** — Syntax, Typsystem, Ownership/NLL, `match`, Generics, Traits und `unsafe`/FFI
- **[Standardbibliothek (`std/`)](../stdlib.md)** — `Vec`, `HashMap`, `Arena`, `SpscI64`, AVX2/NEON-SIMD-`tensor`, `Mutex`/`Scope`, `Poller`, eingebettetes CPython, Arrow & DLPack v1.0
- **[Sparse Registry & Editor-LSP](../registry.md)** — `won publish`, `won add <pkg>@^1.0`, `won update`, Live-`won lsp` und VS Code-Erweiterung
- **[CLI & KI-Agenten-Tooling](../toolchain/CLI-AND-TOOLCHAIN.md)** — `won check --format=json`, `won query`, `won fix`, `won explain` und [WON AI Guide](../ai/WON-AI-GUIDE.md)
- **[Compiler & Bootstrap](../compiler-architecture.md)** — Cold-C11-Seed-Bootstrap und Stage 2 == Stage 3 Konvergenz
- **[Architecture Decision Records (ADR)](../decisions/ADR-001-c-codegen-backend.md)** — ADR-001 bis ADR-012
