# WON v1.5 7-Language Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-14T12:22:11Z`

| Language | Status | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---|---|---|---|---|---|---|
| **WON** | `MEASURED` | 1.192 | 5.221 | 7.425 | 0.454 | 108.7 | 14,512 |
| **C (C11)** | `MEASURED` | 1.174 | 5.218 | 6.034 | 0.411 | 65.7 | 16,144 |
| **C++ (C++17)** | `MEASURED` | 1.178 | 5.217 | 4.901 | — | 396.5 | 17,120 |
| **Rust** | `MEASURED` | 2.103 | 5.212 | 6.562 | — | 299.2 | 4,503,056 |
| **Zig** | `NOT INSTALLED` | — | — | — | — | — | — |
| **Go** | `NOT INSTALLED` | — | — | — | — | — | — |
| **Python 3** | `MEASURED` | 81.152 | 304.374 | 63.629 | 8.289 | — | — |

All `MEASURED` languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, and matching 64-bit FNV-1a digest).
