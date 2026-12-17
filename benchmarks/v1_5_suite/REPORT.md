# WON v4.4.0 Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-17T20:01:59Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across compiled languages (`-O3` + dead-strip/strip for C11, C++17, and WON `--backend-c`; `-C opt-level=3 -C strip=symbols` for Rust; `-OReleaseFast -fstrip` for Zig; `-ldflags="-s -w"` for Go). **WON (KATS)** is the default `wonc build` native SSA + SIMD backend (zero C compiler in the build path). Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** | 0.020 | 5.055 | 1.771 | 3.724 | 0.463 | 16.7 | 18,368 |
| **WON (C11 --backend-c)** | 1.193 | 5.135 | 6.691 | 6.661 | 0.475 | 209.4 | 18,616 |
| **C (C11)** | 1.223 | 5.051 | 6.049 | 5.188 | 0.493 | 92.1 | 14,504 |
| **C++ (C++17)** | 1.216 | 5.070 | 11.132 | 4.618 | 0.486 | 505.9 | 18,792 |
| **Rust** | 1.902 | 5.049 | 6.399 | 5.044 | 0.680 | 267.4 | 355,768 |
| **Python 3** | 70.121 | 300.912 | 86.105 | 15.597 | 10.472 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).
