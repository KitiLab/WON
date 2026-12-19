# Quickstart Tutorial

<div class="won-welcome-mascot">
  <img src="../assets/wontis-avatar.png" alt="Wontis — WON Mascot" />
  <p><strong>Welcome to WON!</strong> Meet <strong>Wontis</strong> — fast, surgical, and zero-overhead. Follow the 5-minute guide below, or try the <a href="../playground/">Interactive CLI Demos</a> right in your browser.</p>
</div>

Get from zero to compiling native, hardware-sealed binaries with **WON `v4.7.0` (KATS NOVA)** in under 5 minutes. See the [Changelog](changelog.md) and [4.7.0 Engineering & Security Report](RELEASE-4.7.0-ENGINEERING-REPORT.md) for what is new.

## 1. Install WON

Install the prebuilt native toolchain (`won` + `wonc` + 55-module `std/`) for **Linux** or **macOS** (`x86_64` and `arm64`):

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
wonc version
```

Expected output:

```text
wonc version 4.7.0 (WON Stage 1/2)
linux-x86_64-gnu
ELF64
```

??? note "Cold Bootstrap from Source (~15 seconds, zero Go/Python/LLVM required)"

    ```bash
    git clone https://github.com/KitiLab/WON.git && cd WON
    sh install.sh --verify
    export PATH="$HOME/.won/bin:$PATH"
    ```

## 2. Optional: Auto-Wire Your Editors & OS File Icons

From your WON checkout, automatically integrate detected editors (VS Code, Zed, Neovim, Helix, Emacs, Sublime, JetBrains) and native `.won` file icons on Linux or macOS:

```bash
bash editors/install-editors.sh
bash os-integration/install-os.sh
```

## 3. Your First Program

Create `hello.won`:

```python
fn main() -> i32:
    println("Hello from WON 4.6.C KATS NOVA!")
    return 0
```

Compile and run using the default **KATS NOVA** native backend (~17 ms compile time, zero C compiler invoked):

```bash
wonc build -o /tmp/hello hello.won && /tmp/hello
```

## 4. Variables, Constants, Types & Functions

WON uses `let` for immutable bindings, `var` for mutable bindings, and `const` for compile-time constants:

```python
const MAX_SCORE: i64 = 100

fn clamp(x: i64, lo: i64, hi: i64) -> i64:
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn main() -> i32:
    var score: i64 = 145
    score = clamp(score, 0, MAX_SCORE)
    println(f"clamped score = {score}")
    return 0
```

## 5. Structs, `impl` Blocks & Exhaustive `match`

```python
enum ParseErr:
    Empty
    Negative(i64)

fn parse_positive(n: i64) -> Result[i64, ParseErr]:
    if n == 0:
        return Result::Err(ParseErr::Empty)
    if n < 0:
        return Result::Err(ParseErr::Negative(n))
    return Result::Ok(n)

fn main() -> i32:
    let out = match parse_positive(42):
        Result::Ok(v) => v
        Result::Err(ParseErr::Empty) => -1
        Result::Err(ParseErr::Negative(bad)) => bad
    println(f"result = {out}")
    return 0
```

## 6. Built-In Compiler & Security Superpowers

```bash
wonc build --seal-caps -o /tmp/hello_sealed hello.won
wonc build --emit-proofs -o /tmp/hello_proofs hello.won
wonc eval tests/golden/v4_0_comptime_eval/test_v4_0_comptime_eval.won
wonc graph hello.won | python3 -m json.tool
```

## Next Steps

- **[Interactive CLI Demos](playground.md)** — Try 10 guided WON scenarios in an interactive terminal simulation.
- **[55-Module Stdlib Reference](stdlib.md)** & **[Stdlib Deep Dive](stdlib-deep-dive.md)** — Detailed architecture and contracts for all core modules.
- **[Silicon + Kernel Seal](security-model.md)** — Hardware `SecretVault`, `mseal()`, seccomp-bpf, Landlock LSM, and `--seal-caps`.
- **[Editors & IDEs](editors.md)** & **[OS File Integration](os-integration.md)** — Full ecosystem setup across 7 editors plus Linux & macOS.
