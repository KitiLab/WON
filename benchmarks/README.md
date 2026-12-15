# Benchmarks Suite

## Overview
This directory contains the public, reproducible benchmark suites for WON.

- **Current Status**: `IMPLEMENTED`
- **Integrity Principle**: Benchmarks strictly compare equivalent implementations across WON, C (C11 `-O3`), C++17 (`-O3`), Rust (`-C opt-level=3`), Zig (`-OReleaseFast`), Go, and Python 3 under identical hardware, optimization, symbol-stripping, and thread-count constraints.
- **Suites**:
  - [`v1_5_suite/REPORT.md`](v1_5_suite/REPORT.md) — 7-language fair suite (`fib_30`, `fnv1a_5m`, pure-WON `Vec[i64]` `array_sum_2m`, pure-WON `HashMap[i64, i64]` `hashmap_100k`, startup, compile time, stripped binary size). Run via `python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15 --write-report`.
  - [`v2_1_hpc/run_hpc_bench.py`](v2_1_hpc/run_hpc_bench.py) — HPC SIMD + multi-core suite comparing WON (`--native` + `std::sync::par` on `T` threads) against both equal-thread C11 (`-O3 -march=native -pthread`, `T` threads) and single-threaded C11 (`-O3 -march=native`, 1 thread).
- **Reference**: See [`../docs/benchmarking.md`](../docs/benchmarking.md) and [`../docs/performance-principles.md`](../docs/performance-principles.md).
