# WON AI Agent Guide (`v1.4`, Edition `2026`)

> **Status**: `IMPLEMENTED` (`v1.4`)
> **Invariant**: Every fenced ```` ```won ```` block in this file is compiled and executed in CI by `ai/guide/verify_ai_guide.py`.

This guide is designed to fit cleanly inside an AI coding agent's context window. Every syntax pattern, stdlib import, ownership rule, and CLI workflow below is verified against the self-hosted `wonc` compiler and native `won` CLI.

## 1. Core Syntax & Ergonomics (`v1.1`)

- 4-space indentation; colon `:` starts blocks.
- Immutable bindings use `let`; mutable bindings use `var`.
- Boolean operators: `and`, `or`, `not`, `!`. Branches: `if` / `elif` / `else`.
- Ranges: `for i in 0..5:` (exclusive) and `for i in 0..=5:` (inclusive).
- Polymorphic `print(x)` / `println(x)` and f-strings `f"val={x}"`.

```won
fn main() -> i64:
    var sum: i64 = 0
    for i in 1..=5:
        sum = sum + i
    let ok = not (sum != 15)
    if not ok:
        return 1
    println(f"sum={sum}")
    return 0
```

## 2. Owned `String`, `Option`, and Generics with LIFO `Drop` (`v1.2`)

- Heap-owned `String` (`std::strings::string`) and generic `Vec[T]` (`std::collections::vec`) clean themselves up automatically via LIFO `Drop` at scope exit.
- Pass `&mut (*p)` when forwarding a `&mut T` parameter to another function.

```won
import std::strings::string
import std::collections::vec

fn main() -> i64:
    var s = string::string_from("won")
    let _ = string::string_push_str(&mut s, "-v1.4")
    if not string::string_eq_str(&s, "won-v1.4"):
        return 1
    var xs = vec::Vec[i64]::new()
    xs.push(10)
    xs.push(32)
    let total = xs.get(0).unwrap_or(0) + xs.get(1).unwrap_or(0)
    if total != 42:
        return 2
    println(f"{s.as_str()} total={total}")
    return 0
```

## 3. Safe `std::json` & `std::fs` (`v1.3`)

- `std::json::json` implements RFC 8259 parsing and serialization with `Result`-style error handling.
- `std::fs::fs` provides safe file I/O and temporary path helpers.

```won
import std::json::json
import std::fs::fs
import std::strings::string

fn main() -> i64:
    let raw = "{\"lang\":\"WON\",\"ver\":14}"
    let parsed = json::parse(raw)
    if not json::doc_is_ok(&parsed):
        return 1
    let p = fs::temp_path("won_guide_")
    let _ = fs::write_string(p.as_str(), raw)
    let back = fs::read_to_string(p.as_str())
    let _ = fs::remove(p.as_str())
    if not string::string_contains(&back, "WON"):
        return 2
    println("json+fs: ok")
    return 0
```

## 4. Explicit `unsafe:` for Foreign C Calls (`WON-SEC-001`)

- Foreign C headers imported via `#import <header.h>` are exposed under their namespace (e.g., `math::sqrt`).
- Calling any foreign C function outside an `unsafe:` block triggers `WON-SEC-001`.

```won
#import <won_rt.h>

fn main() -> i64:
    var ts: i64 = 0
    unsafe:
        ts = won_rt::won_rt_time_monotonic_ns()
    if ts <= 0:
        return 1
    println("ffi: ok")
    return 0
```

## 5. AI-Native CLI & Query Workflow (`v1.4`)

Use the native `won` binary (zero Python/Go runtime dependency):

- **Type-check with JSON diagnostics**: `won check --format=json file.won`
- **Live compiler semantic queries**:
  - `won query file.won --kind=symbol-def --name=<sym>`
  - `won query file.won --kind=type-at --line=<N>`
  - `won query file.won --kind=references --name=<sym>`
  - `won query file.won --kind=call-graph`
  - `won query file.won --kind=ownership-state`
  - `won query file.won --kind=ffi-contracts`
  - `won query file.won --kind=capabilities`
- **Explain & auto-repair**:
  - `won explain WON-SEC-001 --format=json`
  - `won fix --dry-run --format=json file.won`
  - `won fix --apply --format=json file.won`
- **Machine protocols**: `won rpc` (JSON-RPC 2.0) and `won lsp` (LSP).
