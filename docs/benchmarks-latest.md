<!-- Auto-synced from benchmarks/v1_5_suite/REPORT.md by tools/sync_docs_site.py -->

# WON v3.1.0 Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-16T05:06:43Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across all compiled languages (`-O3` + dead-strip/strip for WON/C/C++, `-C opt-level=3 -C strip=symbols` for Rust, `-OReleaseFast -fstrip` for Zig, `-ldflags="-s -w"` for Go). Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | Status | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| **WON** | `MEASURED` | 1.118 | 5.000 | 6.456 | 6.149 | 0.439 | 126.3 | 14,512 |
| **C (C11)** | `MEASURED` | 1.121 | 5.003 | 6.054 | 5.312 | 0.546 | 100.8 | 14,504 |
| **C++ (C++17)** | `MEASURED` | 1.109 | 5.010 | 12.964 | 4.730 | 0.449 | 467.7 | 18,792 |
| **Rust** | `MEASURED` | 1.796 | 4.977 | 7.625 | 5.119 | 0.625 | 330.7 | 355,768 |
| **Zig** | `NOT INSTALLED` | — | — | — | — | — | — | — |
| **Go** | `NOT INSTALLED` | — | — | — | — | — | — | — |
| **Python 3** | `MEASURED` | 70.176 | 295.895 | 80.841 | 14.356 | 9.422 | — | — |

All `MEASURED` languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).

## Visual Comparison

![WON v3.1.0 Fair Benchmarks](assets/won-benchmarks.svg)

## Multi-Core HPC Suite

Run the fair multi-core HPC comparison (`--native` + `std::sync::par` vs equal-thread C11 `-O3 -march=native -pthread` and 1-thread C11) locally:

```bash
python3 benchmarks/v2_1_hpc/run_hpc_bench.py --wonc ./dist/bin/wonc --trials 15
```
