# WON v4.5.0 Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-18T10:29:47Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across compiled languages (`-O3` + dead-strip/strip for C11, C++17, and WON `--backend-c`; `-C opt-level=3 -C strip=symbols` for Rust; `-OReleaseFast -fstrip` for Zig; `-ldflags="-s -w"` for Go). **WON (KATS)** is the default `wonc build` native SSA + SIMD backend (zero C compiler in the build path). Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** | 0.021 | 5.232 | 3.806 | 4.482 | 0.550 | 33.0 | 18,368 |
| **WON (C11 --backend-c)** | 1.204 | 5.250 | 10.605 | 7.524 | 0.524 | 218.6 | 18,616 |
| **C (C11)** | 1.179 | 5.252 | 7.825 | 6.208 | 0.595 | 97.1 | 14,504 |
| **C++ (C++17)** | 1.154 | 5.214 | 16.145 | 5.172 | 0.487 | 509.6 | 18,792 |
| **Rust** | 1.847 | 5.129 | 10.176 | 5.926 | 0.654 | 295.8 | 355,768 |
| **Python 3** | 70.603 | 308.289 | 99.261 | 18.019 | 9.794 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).
