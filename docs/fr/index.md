<div class="won-hero" markdown="1">

![WON Programming Language Logo](../assets/won-logo.svg)

**Clarté façon Python. Vitesse native de niveau C. Zéro GC. Zéro GIL. Python embarqué sans IPC.**

</div>

WON (`v3.0.0`, Édition 2026) est un **langage de programmation système 100 % auto-hébergé et sans dépendance Go** qui compile le code `.won` via un Typed IR (TIR) vérifié vers du **C11** portable (`--backend=c11`), du **LLVM IR** direct avec annotations `noalias` issues du borrow checker (`--backend=llvm`), ou des binaires natifs rapides via **QBE IL** (`--backend=qbe`).

## Installation en une ligne

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
```

Vérifiez votre chaîne d'outils :

```bash
won version
won doctor
```

## Aperçu en 30 secondes (`v3.0.0`)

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

Compilez et exécutez avec C11, LLVM IR ou QBE :

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
wonc build --backend=llvm --release -o /tmp/hello_llvm hello.won
wonc build --emit-qbe -o /tmp/hello hello.won
```

## Benchmarks vérifiés (`v3.0.0`)

![WON v3.0 Fair Benchmarks](../assets/won-benchmarks.svg)

Consultez le rapport complet sur 7 langages et la suite HPC multicœur sur la page [Benchmarks en direct](../benchmarks-latest.md).

## Architecture

![WON Self-Hosted Compiler Architecture](../assets/won-architecture.svg)

## Aller plus loin

- **[Spécification du langage](../language-spec/README.md)** — syntaxe, système de types, possession/NLL, `match`, génériques, traits et `unsafe`/FFI
- **[Bibliothèque standard (`std/`)](../stdlib.md)** — `Vec`, `HashMap`, `Arena`, `SpscI64`, `tensor` SIMD AVX2/NEON, `Mutex`/`Scope`, `Poller`, CPython embarqué, Arrow & DLPack v1.0
- **[Registre sparse & LSP](../registry.md)** — `won publish`, `won add <pkg>@^1.0`, `won update`, `won lsp` et extension VS Code
- **[CLI & outillage pour agents IA](../toolchain/CLI-AND-TOOLCHAIN.md)** — `won check --format=json`, `won query`, `won fix`, `won explain` et le [Guide IA WON](../ai/WON-AI-GUIDE.md)
- **[Compilateur & bootstrap](../compiler-architecture.md)** — amorçage à froid depuis graine C11 et convergence Stage 2 == Stage 3
- **[Architecture Decision Records (ADR)](../decisions/ADR-001-c-codegen-backend.md)** — ADR-001 à ADR-012
