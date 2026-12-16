# WON v3.3.0 Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-16T12:20:16Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust; `-OReleaseFast -fstrip` for Zig; `-ldflags="-s -w"` for Go). **WON (Native x86_64)** uses the zero-C-codegen `--backend=native` SSA IR + 17-pass optimizer directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | Status | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (C11 --release)** | `MEASURED` | 1.142 | 4.994 | 5.716 | 5.752 | 0.389 | 131.0 | 14,512 |
| **WON (Native x86_64)** | `MEASURED` | 2.155 | 5.030 | 9.860 | 8.889 | 0.383 | 26.8 | 109,368 |
| **C (C11)** | `MEASURED` | 1.115 | 4.954 | 5.419 | 4.921 | 0.387 | 81.5 | 14,504 |
| **C++ (C++17)** | `MEASURED` | 1.127 | 5.074 | 11.952 | 4.429 | 0.375 | 439.1 | 18,792 |
| **Rust** | `MEASURED` | 2.008 | 4.968 | 6.615 | 4.561 | 0.548 | 239.2 | 355,816 |
| **Zig** | `NOT INSTALLED` | — | — | — | — | — | — | — |
| **Go** | `NOT INSTALLED` | — | — | — | — | — | — | — |
| **Python 3** | `MEASURED` | 72.071 | 310.764 | 89.639 | 16.012 | 9.958 | — | — |

All `MEASURED` languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).
