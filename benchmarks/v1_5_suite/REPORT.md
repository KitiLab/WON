# WON v1.5 7-Language Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-14T12:51:11Z`

| Language | Status | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---|---|---|---|---|---|---|
| **WON** | `MEASURED` | 1.203 | 5.112 | 8.836 | 0.435 | 94.6 | 14,504 |
| **C (C11)** | `MEASURED` | 1.166 | 5.236 | 8.685 | 0.410 | 69.3 | 16,144 |
| **C++ (C++17)** | `MEASURED` | 1.169 | 5.180 | 9.135 | — | 348.1 | 17,120 |
| **Rust** | `MEASURED` | 2.130 | 5.253 | 10.125 | — | 299.3 | 4,503,056 |
| **Zig** | `NOT INSTALLED` | — | — | — | — | — | — |
| **Go** | `NOT INSTALLED` | — | — | — | — | — | — |
| **Python 3** | `MEASURED` | 71.174 | 309.973 | 82.350 | 9.736 | — | — |

All `MEASURED` languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, and matching 64-bit FNV-1a digest).
