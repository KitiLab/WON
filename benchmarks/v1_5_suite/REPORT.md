# WON v4.0.0 (AETHER Core) Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-16T19:19:50Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust; `-OReleaseFast -fstrip` for Zig; `-ldflags="-s -w"` for Go). **WON (KATS)** uses the zero-C-codegen `--backend=kats` Dominator-SSA + SIMD native optimizer directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (C11 --release)** | 1.205 | 5.155 | 7.419 | 6.694 | 0.520 | 139.0 | 14,512 |
| **WON (KATS)** | 0.636 | 5.117 | 7.714 | 7.682 | 0.519 | 31.7 | 113,656 |
| **C (C11)** | 1.168 | 5.176 | 7.933 | 6.239 | 0.489 | 88.9 | 14,504 |
| **C++ (C++17)** | 1.146 | 5.081 | 12.524 | 4.521 | 0.509 | 480.9 | 18,792 |
| **Rust** | 2.103 | 5.124 | 8.109 | 4.808 | 0.672 | 249.8 | 355,816 |
| **Python 3** | 70.095 | 305.994 | 91.684 | 15.889 | 8.909 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).
