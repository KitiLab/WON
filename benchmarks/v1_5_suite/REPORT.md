# WON v1.5 7-Language Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `10` (median) | **Generated**: `2026-12-14T11:45:03Z`

| Language | Status | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---|---|---|---|---|---|---|
| **WON** | `MEASURED` | 1.188 | 5.242 | 10.967 | 0.401 | 93.2 | 14,504 |
| **C (C11)** | `MEASURED` | 1.165 | 5.226 | 8.322 | 0.400 | 68.6 | 16,144 |
| **C++ (C++17)** | `MEASURED` | 1.129 | 5.062 | 6.542 | — | 335.1 | 17,120 |
| **Rust** | `MEASURED` | 2.112 | 5.163 | 9.713 | — | 116.9 | 4,503,056 |
| **Zig** | `NOT INSTALLED` | — | — | — | — | — | — |
| **Go** | `NOT INSTALLED` | — | — | — | — | — | — |
| **Python 3** | `MEASURED` | 71.363 | 303.248 | 68.679 | 9.008 | — | — |

All `MEASURED` languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, and matching 64-bit FNV-1a digest).
