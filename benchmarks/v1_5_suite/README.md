# WON v3.3.0 Public Multi-Language Benchmark Suite

> **Status**: `IMPLEMENTED` (`v3.3.0`)
> **Targets**: WON (`--backend=c11 --release`), WON (`--backend=native`), C (C11), C++ (C++17), Rust, Zig, Go, Python 3
> **Runner**: `benchmarks/v1_5_suite/run_benchmarks.py`

## Methodology

Every language implements the **exact same deterministic algorithms** and prints the same verification checksums so the harness rejects any mismatched computation:

1. **`fib_30`**: Recursive Fibonacci `fib(30) == 832040` (function-call overhead & branch prediction).
2. **`fnv1a_5m`**: 5,000,000-iteration FNV-1a 64-bit hash loop (tight integer arithmetic & register allocation).
3. **`array_sum_2m`**: Allocate and sum 2,000,000 `int64` elements (`1999999000000`) using pure `Vec[i64]` (memory bandwidth & loop codegen).
4. **`hashmap_100k`**: Insert and sum 100,000 key-value pairs (`14999950000`) using pure `HashMap[i64, i64]` (hashing & probing).
5. **`startup`**: Empty/minimal process startup latency (median wall-clock ms).
6. **`binary_bytes`**: Release binary footprint on disk.
7. **`compile_ms`**: Cold compilation wall-clock time.

### Fairness Rules
- All C-toolchain compiled languages use equal optimization and symbol-stripping flags (`wonc build --release`, `cc -std=c11 -O3 -s`, `c++ -std=c++17 -O3 -s`, `rustc -C opt-level=3 -C strip=symbols`, `zig build-exe -OReleaseFast -fstrip`, `go build -ldflags="-s -w"`).
- **WON (`--backend=native`)** compiles directly via the self-hosted `x86_64` SSA IR + 15-pass optimizer with zero C/LLVM codegen (automatically marked `UNSUPPORTED_ARCH` on non-`x86_64` hosts).
- Each workload runs warmups followed by measured trials (default 15 trials; `--quick` runs 3 trials for CI) and reports the **median** in milliseconds.
- Any language toolchain not installed on the local machine is transparently reported as `NOT INSTALLED` — no numbers are ever estimated or extrapolated.

## Reproduce Locally

```bash
python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15 --write-report
python3 tools/sync_docs_site.py
```

See [REPORT.md](REPORT.md) for the latest measured output from this repository's host environment.
