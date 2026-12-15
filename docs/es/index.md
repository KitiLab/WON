<div class="won-hero" markdown="1">

![WON Programming Language Logo](../assets/won-logo.svg)

**Claridad estilo Python. Velocidad nativa de clase C. Cero GC. Cero GIL. Python integrado sin IPC.**

</div>

WON (`v3.0.0`, Edición 2026) es un **lenguaje de programación de sistemas 100% autoalojado y libre de Go** que compila código `.won` a través de un Typed IR (TIR) verificado hacia **C11** portable (`--backend=c11`), **LLVM IR** directo con pistas `noalias` del verificador de préstamos (`--backend=llvm`), o binarios nativos rápidos con **QBE IL** (`--backend=qbe`).

## Instalación en una línea

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
```

Verifica tu cadena de herramientas:

```bash
won version
won doctor
```

## Prueba rápida en 30 segundos (`v3.0.0`)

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

Compila y ejecuta con C11, LLVM IR o QBE:

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
wonc build --backend=llvm --release -o /tmp/hello_llvm hello.won
wonc build --emit-qbe -o /tmp/hello hello.won
```

## Benchmarks verificados (`v3.0.0`)

![WON v3.0 Fair Benchmarks](../assets/won-benchmarks.svg)

Consulta el informe completo de 7 lenguajes y la suite HPC multinúcleo en la página de [Benchmarks en vivo](../benchmarks-latest.md).

## Arquitectura

![WON Self-Hosted Compiler Architecture](../assets/won-architecture.svg)

## Próximos pasos

- **[Especificación del lenguaje](../language-spec/README.md)** — sintaxis, sistema de tipos, propiedad/NLL, `match`, genéricos, traits y `unsafe`/FFI
- **[Biblioteca estándar (`std/`)](../stdlib.md)** — `Vec`, `HashMap`, `Arena`, `SpscI64`, `tensor` SIMD AVX2/NEON, `Mutex`/`Scope`, `Poller`, CPython integrado, Arrow y DLPack v1.0
- **[Registro disperso y LSP](../registry.md)** — `won publish`, `won add <pkg>@^1.0`, `won update`, `won lsp` en vivo y extensión para VS Code
- **[CLI y herramientas para agentes IA](../toolchain/CLI-AND-TOOLCHAIN.md)** — `won check --format=json`, `won query`, `won fix`, `won explain` y la [Guía IA de WON](../ai/WON-AI-GUIDE.md)
- **[Compilador y bootstrap](../compiler-architecture.md)** — arranque en frío desde semilla C11 y convergencia Stage 2 == Stage 3
- **[Registros de decisión de arquitectura (ADR)](../decisions/ADR-001-c-codegen-backend.md)** — ADR-001 a ADR-012
