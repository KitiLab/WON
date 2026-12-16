# Getting Started with WON

This tutorial walks through installing WON, writing your first program, compiling with both the default C11 backend and the self-hosted native `x86_64` backend, structuring a multi-file project with `won.toml`, running tests, and using compile-time ownership checks.

## Prerequisites

WON requires only a standard C11 compiler (`clang` or `gcc`) for bootstrapping and the default C11 backend. No Go, Python runtime, or LLVM SDK is needed.

## 1. Install the Toolchain

=== "Installer Script (macOS / Linux)"

    ```bash
    curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
    export PATH="$HOME/.won/bin:$PATH"
    ```

=== "Cold Bootstrap from Source"

    ```bash
    git clone https://github.com/KitiLab/WON.git && cd WON
    sh install.sh --verify
    export PATH="$HOME/.won/bin:$PATH"
    ```

Verify the installation:

```bash
won version
won doctor
```

`won doctor` checks that `wonc`, your host C11 compiler, and standard library include paths are configured.

## 2. Write and Run Your First Program

Create a file named `hello.won`:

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
    let shape = Shape::Rect(6, 7)
    let res: Option[i64] = Option::Some(area(shape))
    println(f"Hello from WON 3.3.0! area={res.unwrap()}")
    return 0
```

Compile and run with the **default C11 backend** (`--release` for maximum `-O3` runtime speed and ~14.5 KB stripped binaries):

```bash
wonc build --release -o /tmp/hello hello.won
/tmp/hello
```

Or compile directly with the **self-hosted Native `x86_64` backend** (`--backend=native` — zero C/LLVM codegen, ~5× faster compile times, works from any working directory on Linux & macOS `x86_64`):

```bash
wonc build --backend=native -o /tmp/hello_nat hello.won
/tmp/hello_nat
```

To inspect the emitted `x86_64` assembly, add `--emit-asm`:

```bash
wonc build --backend=native --emit-asm -o /tmp/hello_nat hello.won
```

Expected output from both backends:

```text
Hello from WON 3.3.0! area=42
```

## 3. Create a Project with `won new`

Scaffold a standard project layout:

```bash
won new myapp
cd myapp
```

This creates:

```text
myapp/
├── won.toml
└── src/
    └── main.won
```

Common project commands:

```bash
won check              # Type-check and run NLL borrow checker
won build --release    # Build an optimized native binary
won run                # Compile and execute src/main.won
won test               # Run unit tests
won fmt                # Format .won files with 4-space indentation
```

## 4. Compile-Time Ownership in 60 Seconds

WON enforces affine ownership and non-lexical lifetimes (NLL) at compile time without a garbage collector:

- Assigning or passing an owned value moves it; reading it afterward triggers `WON-MEM-001`.
- Returning a reference to a local variable triggers `WON-MEM-003`.
- Taking overlapping mutable borrows triggers `WON-MEM-005`.

You can inspect any diagnostic code from the command line:

```bash
won explain WON-MEM-001
won check --format=json src/main.won
```

## 5. Next Steps

- Read the [Language Specification](language-spec/README.md) for grammar, types, ownership, and concurrency rules.
- Explore the [Native `x86_64` Backend](native-backend.md) for SSA IR passes, register allocation, and native self-hosting.
- Browse the [Standard Library Reference](stdlib.md) for `Vec`, `HashMap`, `Arena`, `Scope`, `Mutex`, SIMD `tensor`, and portable GPU compute.
- See [Embedded Python & Interop](embedded-python.md) to call CPython in-process with `PyMemoryView`.
- Check the [CLI & Toolchain Guide](toolchain/CLI-AND-TOOLCHAIN.md) for `won query`, `won fix`, and `won lsp`.
