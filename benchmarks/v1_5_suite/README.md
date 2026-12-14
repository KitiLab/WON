# WON v1.5 Public 7-Language Benchmark Suite

> **Status**: `IMPLEMENTED` (`v1.5`)
> **Languages**: WON, C (C11), C++ (C++17), Rust, Zig, Go, Python 3
> **Runner**: `benchmarks/v1_5_suite/run_benchmarks.py`

## Methodology

Every language implements the **exact same deterministic algorithms** and prints the same verification checksums so the harness rejects any mismatched computation:

1. **`fib_30`**: Recursive Fibonacci `fib(30) == 832040` (function-call overhead & branch prediction).
2. **`fnv1a_5m`**: 5,000,000-iteration FNV-1a 64-bit hash loop (tight integer arithmetic & register allocation).
3. **`array_sum_2m`**: Allocate and sum 2,000,000 `int64` elements (`1999999000000`) (memory bandwidth & loop codegen).
4. **`startup`**: Empty/minimal process startup latency (median wall-clock ms).
5. **`binary_bytes`**: Release binary footprint on disk.
6. **`compile_ms`**: Cold release compilation wall-clock time.

### Fairness Rules
- All compiled languages use their standard release optimization flag (`wonc build --release`, `cc -O3`, `c++ -O3`, `rustc -O`, `zig build-exe -OReleaseFast`, `go build`).
- Each workload runs warmups followed by measured trials (default 15 trials, `--quick` runs 3 trials for CI) and reports the **median** in milliseconds.
- Any language toolchain not installed on the local machine is transparently reported as `NOT INSTALLED` — no numbers are ever estimated or extrapolated.

## Reproduce Locally

```bash
python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc dist/bin/wonc
```

See [REPORT.md](REPORT.md) for the latest measured output from this repository's host environment.
