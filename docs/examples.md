# Examples & Cookbook

Complete, idiomatic **WON `v4.7.0`** programs you can copy, compile, and run immediately with `wonc build`.

## 1. Fast CLI & Math Utility

A zero-overhead command-line utility using `std::core::math`:

```python
import std::core::math

fn sum_squares(n: i64) -> i64:
    var total: i64 = 0
    var i: i64 = 1
    while i <= n:
        total = total + i * i
        i = i + 1
    return total

fn main() -> i32:
    let g = math::gcd_u64(48, 18)
    let p = math::pow_u64(2, 10)
    let s = sum_squares(10)
    println(f"gcd={g} pow={p} sum_squares={s}")
    return 0
```

```bash
wonc build -o /tmp/math_cli math_cli.won && /tmp/math_cli
# Output: gcd=6 pow=1024 sum_squares=385
```

## 2. Error Handling with `Result[T, E]` & `match`

Explicit, zero-exception error propagation with exhaustive pattern matching:

```python
enum MathErr:
    DivByZero
    Overflow

fn safe_div(a: i64, b: i64) -> Result[i64, MathErr]:
    if b == 0:
        return Result::Err(MathErr::DivByZero)
    return Result::Ok(a / b)

fn main() -> i32:
    let ok_val = match safe_div(84, 2):
        Result::Ok(v) => v
        Result::Err(MathErr::DivByZero) => -1
        Result::Err(MathErr::Overflow) => -2

    let err_val = match safe_div(10, 0):
        Result::Ok(v) => v
        Result::Err(MathErr::DivByZero) => -1
        Result::Err(MathErr::Overflow) => -2

    println(f"ok={ok_val} err={err_val}")
    return 0
```

## 3. High-Speed `Vec[i64]` & `HashMap[i64, i64]`

KATS NOVA automatically optimizes `Vec::push` loops into 64-byte (`4× v128`) cache-line SIMD fills and `HashMap` lookups into 16-way SwissTable SIMD probing:

```python
fn main() -> i32:
    var v = Vec[i64]::new()
    var i: i64 = 0
    while i < 100000:
        v.push(i)
        i = i + 1

    var sum: i64 = 0
    i = 0
    while i < v.len():
        sum = sum + v.get(i)
        i = i + 1

    var m = HashMap[i64, i64]::new()
    i = 0
    while i < 10000:
        m.insert(i, i * 3)
        i = i + 1

    println(f"vec_sum={sum} map_val={m.get(5000)}")
    return 0
```

## 4. JSON DOM Parsing, Dot-Path Query & Pretty-Print (`std::json`)

Zero-`unsafe` JSON parsing, path querying, and formatting without external dependencies:

```python
import std::json::json
import std::strings::string

fn main() -> i32:
    var raw = string::string_from("{\"language\":\"WON\",\"release\":\"4.6.A\",\"ports\":[8080,8443]}")
    var doc = json::parse_string(&raw)
    var q = string::string_from("ports.1")
    let node = json::query_path(&doc, &q)
    println(f"https port = {json::as_i64(&doc, node).unwrap_or(0)}")

    var pretty = json::pretty_print(&doc)
    pretty.println()

    pretty.release()
    q.release()
    raw.release()
    return 0
```

## 5. Zero-GIL Concurrency (`std::sync`)

Lock-free atomics and single-producer/single-consumer ring buffers (`SpscI64`) verified with zero ThreadSanitizer data races:

```python
import std::sync::spsc
import std::sync::sync

fn main() -> i32:
    var atom = sync::atomic_i64_new(0)
    let _a = sync::atomic_i64_fetch_add(&mut atom, 40)
    let _b = sync::atomic_i64_fetch_add(&mut atom, 2)

    var q = spsc::spsc_new(16)
    let _p = spsc::spsc_push(&mut q, sync::atomic_i64_load(&atom))
    var out: i64 = 0
    if spsc::spsc_pop(&mut q, &mut out):
        println(f"received from lock-free ring = {out}")
    spsc::spsc_free(&mut q)
    return 0
```

## 6. Pure-WON SHA-256 & HMAC-SHA256 (`std::crypto::sha256`)

Compute FIPS 180-4 SHA-256 digests and RFC 2104 HMAC-SHA256 signatures with zero `unsafe`:

```python
import std::crypto::sha256
import std::strings::string

fn main() -> i32:
    var msg = string::string_from("hello won")
    var key = string::string_from("shared-secret")
    var digest = sha256::sha256_string(&msg)
    var mac = sha256::hmac_sha256_string(&key, &msg)
    digest.println()
    mac.println()

    mac.release()
    digest.release()
    key.release()
    msg.release()
    return 0
```

## 7. Zero-Copy Embedded Python (`std::python::cpython`)

Share a WON heap buffer directly with CPython via `PyMemoryView_FromMemory` with zero serialization or IPC:

```python
import std::collections::vec
import std::python::cpython

fn main() -> i32:
    if cpython::init() == false:
        return 1

    var buf = vec::i64buf_new()
    vec::i64buf_push(&mut buf, 10 as i64)
    vec::i64buf_push(&mut buf, 20 as i64)
    vec::i64buf_push(&mut buf, 30 as i64)

    let _bind = cpython::bind_i64buf_zerocopy("won_buf", &mut buf, true)
    let _run = cpython::run("v = won_buf.cast('q')\nfor i in range(len(v)): v[i] *= 2\n")
    let total = cpython::eval_i64("sum(v)", 0 as i64)
    println(f"python mutated sum = {total}")

    let _cleanup = cpython::run("del v, won_buf")
    let _fin = cpython::finalize()
    vec::i64buf_free(&mut buf)
    return 0
```

## 8. C FFI & Capability Auditing

External C calls must be explicitly scoped inside `unsafe:` blocks, and `wonc audit` enforces a capability manifest at compile time:

```python
#import <won_rt.h>

fn main() -> i32:
    var ns: i64 = 0
    unsafe:
        ns = won_rt::won_rt_time_monotonic_ns()
    if ns > 0:
        println("monotonic clock OK")
        return 0
    return 1
```

```bash
wonc audit --allow-caps=ffi,time clock_demo.won
```

## 9. Collections, Sorting & Descriptive Statistics

Use `DequeI64`, `MinHeapI64`, `HashSetI64`, `BitSet`, `std::algo::sort`, and `std::math::stats` with zero `unsafe`:

```python
import std::algo::sort
import std::collections::deque
import std::collections::heap
import std::collections::vec
import std::math::stats

fn main() -> i32:
    var arr = vec::i64buf_new()
    let _ = vec::i64buf_push(&mut arr, 42)
    let _ = vec::i64buf_push(&mut arr, 7)
    let _ = vec::i64buf_push(&mut arr, 19)
    let _ = vec::i64buf_push(&mut arr, 7)

    println(f"sum={stats::sum_i64(&arr)} median={stats::median_i64(&arr).unwrap_or(0)}")
    sort::sort_i64(&mut arr)
    let uniq = sort::dedup_sorted_i64(&mut arr)
    let idx = sort::binary_search_i64(&arr, 19)
    println(f"unique={uniq} idx_of_19={idx}")
    vec::i64buf_free(&mut arr)

    var dq = deque::deque_new()
    deque::deque_push_back(&mut dq, 10)
    deque::deque_push_front(&mut dq, 5)
    println(f"front={deque::deque_pop_front(&mut dq).unwrap_or(0)}")
    deque::deque_free(&mut dq)

    var hp = heap::heap_new()
    heap::heap_push(&mut hp, 30)
    heap::heap_push(&mut hp, 5)
    println(f"min={heap::heap_pop(&mut hp).unwrap_or(0)}")
    heap::heap_free(&mut hp)
    return 0
```

## 10. Base64, Hex, CRC-32, UUID v4 & ISO-8601 Logging

```python
import std::crypto::crc32
import std::crypto::uuid
import std::encoding::base64
import std::encoding::hex
import std::log::log
import std::strings::string
import std::text::fmt

fn main() -> i32:
    var msg = string::string_from("WON 4.6.A")
    var b64 = base64::base64_encode(&msg)
    var hx = hex::hex_encode(&msg)
    var id = uuid::uuid_v4()
    var crc = fmt::fmt_hex_u64(crc32::crc32_str("123456789") as u64, false)

    b64.println()
    hx.println()
    id.println()
    crc.println()
    log::log_info("encoding demo completed")

    crc.release()
    id.release()
    hx.release()
    b64.release()
    msg.release()
    return 0
```

## 11. Silicon + Kernel Seal (`std::security::seal` + `--seal-caps`)

Protect secrets in RAM with `SecretVault` (`mlock` + `MADV_DONTDUMP` + Intel MPK/PKU `WRPKRU` or `PROT_NONE`) and lock down syscalls irreversibly before signing:

```python
import std::crypto::sha256
import std::security::seal
import std::strings::string

fn main() -> i32:
    var vault = seal::vault_new(4096 as u64)
    let _ = seal::vault_write_str(&vault, 0 as u64, "signing-key-2026")
    let _ = seal::lockdown_compute_only()

    var key = seal::vault_read_string(&vault, 0 as u64, 16 as u64)
    var payload = string::string_from("tx:1000")
    var mac = sha256::hmac_sha256_string(&key, &payload)
    mac.println()

    mac.release()
    payload.release()
    key.release()
    seal::vault_destroy(&mut vault)
    return 0
```

```bash
wonc build --seal-caps signer.won -o signer && ./signer
```

## Seven Zero-`unsafe` Native CLI Utilities (`examples/tools/`)

All seven utilities in [`examples/tools/`](https://github.com/KitiLab/WON/tree/main/examples/tools) compile to 22–39 KB native KATS binaries with zero `unsafe` blocks and are differential-tested against GNU tools + ASan/LSan/UBSan:

- **`wonwc.won`** — Multi-file `wc` clone (`-l`, `-w`, `-c`, totals)
- **`wongrep.won`** — `grep` clone (`-c`, `-n`, `-i`, `-v`, POSIX exit codes)
- **`wonsha256.won`** — `sha256sum` clone + `-s <text>` + `--hmac <key> <file>`
- **`woncsv.won`** — RFC 4180 CSV inspector (`summary`, `get`, numeric column `stats`)
- **`wonvault.won`** — Silicon + Kernel Sealed HMAC-SHA256 signer & verifier (`--seal-caps`)
- **`wonjq.won`** — JSON pretty-printer, minifier, and dot-path query tool (`jq` clone)
- **`wonb64.won`** — Base64, Hex, URL, IEEE CRC-32, and CSPRNG UUID v4 swiss-army CLI

## Pure-Stdlib Capability-Sealed Snippet (`4.7.A`)

Run vetted pure-compute standard library modules (`vec`, `hashmap`, `string`, `sha256`, `json`, `regex`, `toml`) under strict default-deny `seccomp-BPF` isolation (`--allow-caps=stdlib --seal-caps`), with zero filesystem, network, process, or environment access:

```won
import std::collections::vec
import std::collections::hashmap
import std::strings::string
import std::crypto::sha256

fn main() -> i64:
    var nums = vec::i64buf_new()
    let _p1 = vec::i64buf_push(&mut nums, 10)
    let _p2 = vec::i64buf_push(&mut nums, 20)
    let _p3 = vec::i64buf_push(&mut nums, 12)
    let total = vec::i64buf_sum(&nums)

    var scores = hashmap::hashmap_i64_new()
    let _ins = hashmap::hashmap_i64_insert(&mut scores, 1, total)

    let msg = string::string_from("WON 4.7.A sealed stdlib")
    let digest = sha256::sha256_hex(msg.ptr as *const u8, msg.len)

    println(total)
    println(scores.len)
    println(digest.len)
    vec::i64buf_free(&mut nums)
    return 0
```

```bash
wonc build --release --allow-caps=stdlib --seal-caps -o sealed_stdlib_demo examples/v4_7_a_mcp_and_stdlib/sealed_stdlib_demo.won
./sealed_stdlib_demo
```

See also [Native MCP Server (`2026-07-28`)](mcp.md) and [Formal Verification Architecture](architecture/formal-verification/OVERVIEW.md).
