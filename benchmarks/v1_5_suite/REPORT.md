# WON v4.3.0 (KATS APEX) Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-17T17:51:47Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust). **WON (KATS)** uses the zero-C-codegen `--backend=kats` Dominator-SSA + 8-wide SIMD + strip-mined `Vec::push` + per-slot natural-loop hoisting + bottom-tested loop inversion native optimizer directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** | **0.651** | 5.224 | 7.515 | 5.183 | 0.505 | **17.4** | 18,264 |
| **WON (C11 --release)** | 1.202 | 5.129 | 8.286 | 7.331 | 0.430 | 213.6 | 18,608 |
| **C (C11)** | 1.124 | 4.985 | **6.890** | 5.673 | **0.389** | 89.7 | **14,504** |
| **C++ (C++17)** | 1.107 | 4.980 | 11.499 | **4.334** | 0.405 | 494.6 | 18,792 |
| **Rust** | 2.017 | **4.974** | 7.834 | 4.776 | 0.561 | 285.5 | 355,816 |
| **Python 3** | 68.868 | 299.754 | 82.653 | 14.518 | 9.289 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).
