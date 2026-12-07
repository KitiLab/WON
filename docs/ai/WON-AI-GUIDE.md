# WON Official Versioned AI Guide

Version: `0.3.0-phase3` (`wonc 0.3.0-selfhosted`, schema `won.cli/v1`)
Targets: `linux-x86_64-gnu`, `macos-x86_64`, `macos-arm64`

## 1. Authoritative Syntax Rules (Tested with `wonc`)

- **Indentation**: 4 spaces. Never mix tabs. Colons (`:`) require a newline and indented body (`WON-SYN-001`).
- **Boolean Operators**: `and`, `or`, `!` (not `&&`/`||`). Branches use `if` / `elif` / `else`.
- **String Interpolation**: `{` inside double-quoted strings starts interpolation.
- **FFI Safety**: All calls into C namespaces (`won_rt::`, `zlib::`, `sqlite3::`) MUST appear inside `unsafe:` (`WON-SEC-001`).
- **Borrowing**: `&mut T` references are move-only; forward mutable borrows as `&mut (*p)`.

## 2. Minimal Verified Example

```won
fn fib(n: i32) -> i32:
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)

fn main() -> i32:
    return fib(7)
```

## 3. Agent Verification Workflow (100% Offline, Provider-Neutral)

1. `won context` — read compact project metadata & entry facts.
2. `won inspect <file.won>` — inspect real AST/checker/TIR symbols (`won.cli/v1` JSON).
3. `won query <file.won> <symbol>` — inspect symbol definition & references.
4. `won check --format=json <file.won>` — validate syntax, safety (`WON-SEC-001`), and TIR.
5. `won explain <CODE> --format=json` — inspect language rule & example.
6. `won fix --dry-run --format=json <file.won>` then `won fix --apply --format=json <file.won>`.
7. `won test --format=json` and `won build --format=json` -> execute native binary.

## 4. Unsupported / Pending Features (Do Not Emit)

- Closures (pending owner approval)
- User-defined `impl Drop` (pending owner approval)
- Arbitrary dynamic trait objects (`dyn Trait`)
