<div class="won-hero" markdown="1">

![WON Programming Language Logo](../assets/won-logo.svg)

**Python のような明瞭さ。C クラスのネイティブ速度。GC なし。GIL なし。Zero-IPC 組み込み Python。**

</div>

WON（`v3.0.0`, Edition 2026）は、**100% セルフホスト・Go 非依存のシステムプログラミング言語**です。検証済み Typed IR（TIR）を介して `.won` ソースをポータブルな **C11**（`--backend=c11`）、ボローチェッカーによる `noalias` ヒント付きの直接 **LLVM IR**（`--backend=llvm`）、または高速な **QBE IL**（`--backend=qbe`）ネイティブバイナリへコンパイルします。

## ワンラインインストール

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
```

ツールチェーンの確認：

```bash
won version
won doctor
```

## 30 秒でわかる WON（`v3.0.0`）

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

C11、LLVM IR、または QBE バックエンドでビルドして実行：

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
wonc build --backend=llvm --release -o /tmp/hello_llvm hello.won
wonc build --emit-qbe -o /tmp/hello hello.won
```

## 公正な検証済みベンチマーク（`v3.0.0`）

![WON v3.0 Fair Benchmarks](../assets/won-benchmarks.svg)

7 言語の完全比較およびマルチコア HPC スイートは [ライブベンチマーク](../benchmarks-latest.md) をご覧ください。

## アーキテクチャ

![WON Self-Hosted Compiler Architecture](../assets/won-architecture.svg)

## 次のステップ

- **[言語仕様](../language-spec/README.md)** — 構文、型システム、所有権/NLL、`match`、ジェネリクス、トレイト、`unsafe`/FFI
- **[標準ライブラリ (`std/`)](../stdlib.md)** — `Vec`、`HashMap`、`Arena`、`SpscI64`、AVX2/NEON SIMD `tensor`、`Mutex`/`Scope`、`Poller`、組み込み CPython、Arrow & DLPack v1.0
- **[スパースレジストリと LSP](../registry.md)** — `won publish`、`won add <pkg>@^1.0`、`won update`、ライブ `won lsp`、VS Code 拡張
- **[CLI と AI エージェントツール](../toolchain/CLI-AND-TOOLCHAIN.md)** — `won check --format=json`、`won query`、`won fix`、`won explain`、[WON AI ガイド](../ai/WON-AI-GUIDE.md)
- **[コンパイラとブートストラップ](../compiler-architecture.md)** — コールド C11 シードブートストラップと Stage 2 == Stage 3 収束
- **[アーキテクチャ決定記録 (ADR)](../decisions/ADR-001-c-codegen-backend.md)** — ADR-001 〜 ADR-012
