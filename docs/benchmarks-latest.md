<!-- Auto-synced from benchmarks/v1_5_suite/REPORT.md by tools/sync_docs_site.py -->

# WON v3.3.0 Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-16T11:42:36Z`
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust; `-OReleaseFast -fstrip` for Zig; `-ldflags="-s -w"` for Go). **WON (Native x86_64)** uses the zero-C-codegen `--backend=native` SSA IR + 15-pass optimizer directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

| Language | Status | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (C11 --release)** | `MEASURED` | 1.168 | 5.058 | 5.494 | 5.602 | 0.396 | 135.3 | 14,512 |
| **WON (Native x86_64)** | `MEASURED` | 2.260 | 4.951 | 10.100 | 8.679 | 0.390 | 30.0 | 108,600 |
| **C (C11)** | `MEASURED` | 1.120 | 4.953 | 5.022 | 4.634 | 0.392 | 87.4 | 14,504 |
| **C++ (C++17)** | `MEASURED` | 1.151 | 5.144 | 14.125 | 5.138 | 0.396 | 429.2 | 18,792 |
| **Rust** | `MEASURED` | 2.002 | 4.966 | 7.354 | 4.387 | 0.532 | 282.2 | 355,816 |
| **Zig** | `NOT INSTALLED` | — | — | — | — | — | — | — |
| **Go** | `NOT INSTALLED` | — | — | — | — | — | — | — |
| **Python 3** | `MEASURED` | 70.289 | 312.435 | 99.464 | 17.553 | 10.251 | — | — |

All `MEASURED` languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).

## Visual Comparison

![WON v3.3.0 Fair Benchmarks](assets/won-benchmarks.svg)

## Native `x86_64` Backend Optimization Progression

For pass-by-pass native backend benchmarks (`Passes 1–15`, `4.17×` wall-time speedup and `~4.6–5×` faster builds vs. C11) and Stage 2 == Stage 3 native self-hosting hashes, see the [Native `x86_64` Backend](native-backend.md) guide.

## Multi-Core HPC Suite

Run the fair multi-core HPC comparison (`--native` + `std::sync::par` vs equal-thread C11 `-O3 -march=native -pthread` and 1-thread C11) locally:

```bash
python3 benchmarks/v2_1_hpc/run_hpc_bench.py --wonc ./dist/bin/wonc --trials 15
```
