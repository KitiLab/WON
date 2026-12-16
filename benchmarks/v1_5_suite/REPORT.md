# WON v4.0.1 Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-16T21:05:14Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust; `-OReleaseFast -fstrip` for Zig; `-ldflags="-s -w"` for Go). **WON (KATS)** uses the zero-C-codegen `--backend=kats` Dominator-SSA + SIMD native optimizer directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (C11 --release)** | 1.226 | 5.226 | 5.863 | 4.381 | 0.453 | 128.4 | 14,512 |
| **WON (KATS)** | 0.653 | 5.235 | 6.603 | 5.424 | 0.452 | 31.7 | 114,184 |
| **C (C11)** | 1.183 | 5.270 | 8.118 | 6.495 | 0.556 | 96.8 | 14,504 |
| **C++ (C++17)** | 1.142 | 5.057 | 14.954 | 5.146 | 0.547 | 509.7 | 18,792 |
| **Rust** | 2.027 | 5.008 | 8.990 | 5.447 | 0.770 | 277.9 | 355,816 |
| **Python 3** | 68.697 | 300.565 | 92.317 | 16.103 | 9.919 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).
