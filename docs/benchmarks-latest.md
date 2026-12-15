<!-- Auto-synced from benchmarks/v1_5_suite/REPORT.md by tools/sync_docs_site.py -->

# WON v2.6 7-Language Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-15T11:28:58Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across all compiled languages (`-O3` + dead-strip/strip for WON/C/C++, `-C opt-level=3 -C strip=symbols` for Rust, `-OReleaseFast -fstrip` for Zig, `-ldflags="-s -w"` for Go). Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | Status | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| **WON** | `MEASURED` | 1.147 | 4.980 | 6.219 | 6.063 | 0.415 | 124.5 | 14,512 |
| **C (C11)** | `MEASURED` | 1.127 | 4.989 | 6.257 | 5.446 | 0.433 | 86.0 | 14,504 |
| **C++ (C++17)** | `MEASURED` | 1.114 | 4.982 | 12.826 | 4.794 | 0.408 | 471.9 | 18,792 |
| **Rust** | `MEASURED` | 1.798 | 4.985 | 6.931 | 5.175 | 0.596 | 240.8 | 355,768 |
| **Zig** | `NOT INSTALLED` | — | — | — | — | — | — | — |
| **Go** | `NOT INSTALLED` | — | — | — | — | — | — | — |
| **Python 3** | `MEASURED` | 67.941 | 297.375 | 89.225 | 14.305 | 9.246 | — | — |

All `MEASURED` languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).

## Visual Comparison

![WON v2.6 Fair Benchmarks](assets/won-benchmarks.svg)

## Multi-Core HPC Suite

Run the fair multi-core HPC comparison (`--native` + `std::sync::par` vs equal-thread C11 `-O3 -march=native -pthread` and 1-thread C11) locally:

```bash
python3 benchmarks/v2_1_hpc/run_hpc_bench.py --wonc ./dist/bin/wonc --trials 15
```
