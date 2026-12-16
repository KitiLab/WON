# WON v3.3.0 Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-16T18:14:33Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust; `-OReleaseFast -fstrip` for Zig; `-ldflags="-s -w"` for Go). **WON (KATS)** uses the zero-C-codegen `--backend=kats` Dominator-SSA + SIMD native optimizer directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (C11 --release)** | 1.208 | 5.227 | 5.580 | 5.687 | 0.455 | 130.0 | 14,512 |
| **WON (KATS)** | 0.677 | 5.221 | 6.534 | 7.429 | 0.443 | 26.0 | 117,288 |
| **C (C11)** | 1.191 | 5.221 | 5.181 | 4.804 | 0.450 | 80.1 | 14,504 |
| **C++ (C++17)** | 1.155 | 5.189 | 11.265 | 4.402 | 0.449 | 423.6 | 18,792 |
| **Rust** | 2.066 | 5.107 | 10.767 | 6.300 | 0.826 | 251.2 | 355,816 |
| **Python 3** | 69.633 | 311.714 | 87.886 | 14.881 | 10.097 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).
