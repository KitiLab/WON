# Quickstart Tutorial

Get from zero to compiling native binaries with **WON v4.4.0 (KATS NOVA)** in under 5 minutes.

---

## 1. Install WON

Install the prebuilt native toolchain (`won` + `wonc` + `std/`) for Linux or macOS (`x86_64` and `arm64`):

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
export PATH="$HOME/.won/bin:$PATH"
wonc version
```

Expected output:

```text
wonc version 4.4.0-nova (WON Stage 1/2)
linux-x86_64-gnu
ELF64
```

??? note "Cold Bootstrap from Source (~15 seconds, zero Go/Python/LLVM required)"

    ```bash
    git clone https://github.com/KitiLab/WON.git && cd WON
    sh install.sh --verify
    export PATH="$HOME/.won/bin:$PATH"
    ```

---

## 2. Your First Program

Create `hello.won`:

```python
fn main() -> i32:
    println("Hello from WON v4.4.0 KATS NOVA!")
    return 0
```

Compile and run using the default **KATS NOVA** native backend (~17 ms compile time, zero C compiler invoked):

```bash
wonc build -o /tmp/hello hello.won && /tmp/hello
```

---

## 3. Variables, Types & Functions

WON uses `let` for immutable bindings and `var` for mutable bindings. Types are inferred locally and explicit on function signatures:

```python
fn clamp(x: i64, lo: i64, hi: i64) -> i64:
    if x < lo:
        return lo
    if x > hi:
        return hi
    return x

fn main() -> i32:
    let limit: i64 = 100
    var score: i64 = 145
    score = clamp(score, 0, limit)
    println(f"clamped score = {score}")
    return 0
```

| Primitive | Description |
|---|---|
| `i8`, `i16`, `i32`, `i64` | Signed fixed-width two's-complement integers |
| `u8`, `u16`, `u32`, `u64` | Unsigned fixed-width integers |
| `f32`, `f64` | IEEE-754 floating-point numbers |
| `bool`, `str`, `unit` | Booleans, UTF-8 string slices, and void unit type |

---

## 4. Structs, `impl` Blocks & Methods

Group data with `struct` and attach methods with `impl`. Use `&self` for read-only borrows and `&mut self` for in-place mutation:

```python
struct Counter:
    value: i64

impl Counter:
    fn new(start: i64) -> Counter:
        return Counter { value: start }

    fn add(&mut self, delta: i64):
        self.value = self.value + delta

    fn get(&self) -> i64:
        return self.value

fn main() -> i32:
    var c = Counter::new(10)
    c.add(32)
    println(f"counter = {c.get()}")
    return 0
```

---

## 5. Enums, `Option`/`Result` & Exhaustive `match`

WON has algebraic data types (`enum`) with payloads and compile-time exhaustive `match` checking — no null pointer exceptions:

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
    let r = parse_positive(42)
    let out = match r:
        Result::Ok(v) => v
        Result::Err(ParseErr::Empty) => -1
        Result::Err(ParseErr::Negative(bad)) => bad
    println(f"result = {out}")
    return 0
```

---

## 6. Ownership & Non-Lexical Borrowing

Every heap-backed value (`Vec[T]`, `HashMap[K, V]`, `String`) has a single owner and is deterministically freed when its owner goes out of scope:

- **Move by default**: passing a non-`Copy` value transfers ownership (`WON-MEM-001` catches use-after-move at compile time).
- **Shared borrows (`&T`)**: unlimited simultaneous readers.
- **Exclusive mutable borrow (`&mut T`)**: one writer at a time, with non-lexical lifetimes (NLL) releasing borrows immediately after their last use.

```python
fn sum_vec(xs: &Vec[i64]) -> i64:
    var acc: i64 = 0
    var i: i64 = 0
    let n = xs.len()
    while i < n:
        acc = acc + xs.get(i)
        i = i + 1
    return acc

fn main() -> i32:
    var nums = Vec[i64]::new()
    nums.push(10)
    nums.push(20)
    nums.push(30)
    println(f"sum = {sum_vec(&nums)}")
    return 0
```

---

## 7. Built-In Compiler Superpowers

Beyond fast native compilation, `wonc` ships three built-in analysis and evaluation tools:

```bash
# 1. Inspect formal safety proofs eliminated by KATS
wonc build --emit-proofs -o /tmp/hello hello.won

# 2. Evaluate pure WON programs directly in the comptime SSA VM (~2 ms)
wonc eval tests/golden/v4_0_comptime_eval/test_v4_0_comptime_eval.won

# 3. Export an AI-native won.graph/v1 semantic graph JSON
wonc graph hello.won | python3 -m json.tool

# 4. Emit native assembly (.s) for inspection
wonc build --emit-asm -o /tmp/hello hello.won

# 5. Internal C11 bootstrap/portability target (for --debug, --hardened, or WASI)
wonc build --backend-c --debug -o /tmp/hello_dbg hello.won
```

---

## Next Steps

- **[Examples & Cookbook](examples.md)** — 8 complete, real-world WON programs (CLI, JSON, concurrency, SHA-256, embedded Python, C FFI).
- **[Standard Library Reference](stdlib.md)** — Browse all 23 `std/` modules.
- **[Language Specification](language-spec/README.md)** — Deep dive into grammar, generics, and borrow checking.
- **[KATS NOVA Native Backend](native-backend.md)** — Learn how WON beats C, C++, and Rust on native benchmarks.
