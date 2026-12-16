# WON v4.0.1 Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-16T21:55:06Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust; `-OReleaseFast -fstrip` for Zig; `-ldflags="-s -w"` for Go). **WON (KATS)** uses the zero-C-codegen `--backend=kats` Dominator-SSA + SIMD native optimizer directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (C11 --release)** | 1.204 | 5.098 | 7.973 | 7.382 | 0.560 | 196.6 | 18,608 |
| **WON (KATS)** | 0.619 | 5.219 | 8.781 | 4.494 | 0.587 | 28.5 | 14,168 |
| **C (C11)** | 1.164 | 5.092 | 6.465 | 5.540 | 0.512 | 89.5 | 14,504 |
| **C++ (C++17)** | 1.117 | 4.985 | 11.559 | 4.342 | 0.468 | 486.1 | 18,792 |
| **Rust** | 2.103 | 5.232 | 7.382 | 4.795 | 0.723 | 249.1 | 355,816 |
| **Python 3** | 71.245 | 311.379 | 85.087 | 14.627 | 9.077 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).
