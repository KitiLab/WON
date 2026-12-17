# WON v4.2.0 (KATS Hyperion) Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-17T16:56:29Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust). **WON (KATS)** uses the zero-C-codegen `--backend=kats` Dominator-SSA, 8-wide (`4× v128`, 64 B cache-line) SIMD, direct `/usr/bin/ld`, and SHA-256 `.o` cache pipeline directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** | **0.634** | 5.130 | 8.265 | 5.030 | 0.466 | **18.7** | 18,264 |
| **WON (C11 --release)** | 1.158 | **4.979** | **5.357** | 5.865 | 0.470 | 198.0 | 18,608 |
| **C (C11)** | 1.167 | 5.150 | 6.425 | 5.402 | **0.408** | 88.6 | **14,504** |
| **C++ (C++17)** | 1.111 | 5.008 | 13.310 | 4.813 | 0.435 | 495.5 | 18,792 |
| **Rust** | 2.114 | 5.245 | 6.681 | **4.732** | 0.629 | 759.7 | 355,816 |
| **Python 3** | 72.063 | 310.258 | 82.830 | 15.227 | 9.427 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).
