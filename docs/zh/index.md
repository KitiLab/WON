<div class="won-hero" markdown="1">

![WON Programming Language Logo](../assets/won-logo.svg)

**Python 般的清晰语法，C 级别的原生性能。零垃圾回收（Zero GC），零 GIL，零 IPC 嵌入式 Python。**

</div>

WON（`v3.0.0`，2026 版）是一门 **100% 自举、无 Go 依赖的系统级编程语言**。它通过经过验证的类型化中间表示（TIR）将 `.won` 源码编译为可移植的 **C11**（`--backend=c11`）、带有借用检查器 `noalias` 提示的直接 **LLVM IR**（`--backend=llvm`），或高速 **QBE IL**（`--backend=qbe`）原生二进制文件。

## 一键安装

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
```

验证工具链状态：

```bash
won version
won doctor
```

## 30 秒快速体验（`v3.0.0`）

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

使用 C11、LLVM IR 或 QBE 后端编译并运行：

```bash
wonc build --release -o /tmp/hello hello.won && /tmp/hello
wonc build --backend=llvm --release -o /tmp/hello_llvm hello.won
wonc build --emit-qbe -o /tmp/hello hello.won
```

## 公平基准测试（`v3.0.0`）

![WON v3.0 Fair Benchmarks](../assets/won-benchmarks.svg)

完整 7 语言对比报告与多核 HPC 基准测试请查看 [实时基准测试报告](../benchmarks-latest.md)。

## 编译器架构

![WON Self-Hosted Compiler Architecture](../assets/won-architecture.svg)

## 延伸阅读

- **[语言规范](../language-spec/README.md)** — 语法、类型系统、所有权与非词法生命周期（NLL）、`match`、泛型、Trait 与 `unsafe`/FFI
- **[标准库 (`std/`)](../stdlib.md)** — `Vec`、`HashMap`、`Arena`、`SpscI64`、AVX2/NEON SIMD `tensor`、`Mutex`/`Scope`、`Poller`、嵌入式 CPython、Arrow 与 DLPack v1.0
- **[稀疏包仓库与 LSP](../registry.md)** — `won publish`、`won add <pkg>@^1.0`、`won update`、实时 `won lsp` 及 VS Code 扩展
- **[CLI 与 AI 工具链](../toolchain/CLI-AND-TOOLCHAIN.md)** — `won check --format=json`、`won query`、`won fix`、`won explain` 及 [WON AI 开发指南](../ai/WON-AI-GUIDE.md)
- **[编译器与自举收敛](../compiler-architecture.md)** — 纯 C11 种子冷自举与 Stage 2 == Stage 3 二进制一致性验证
- **[架构决策记录 (ADR)](../decisions/ADR-001-c-codegen-backend.md)** — ADR-001 至 ADR-012
