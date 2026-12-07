# Compiler Throughput Parity Benchmarks (`wonc0` vs `wonc2`)

Date: 2026-12-07
Host: `macos-x86_64` (macOS 26.7.3, Apple Clang 21.0.0, Go 1.27.4)
Workload: Self-hosted compiler root `compiler/wonc/main.won` (all compiler modules)
Methodology: 3 sequential runs per command via `time.perf_counter()` under identical host conditions.

## Measured Results

| Operation | Compiler | Min (s) | Mean (s) | Max (s) | Speedup vs `wonc0` |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `check compiler/wonc/main.won` | `wonc0` (Go) | 4.5736 | 4.6896 | 4.8446 | 1.00x |
| `check compiler/wonc/main.won` | `wonc2` (WON) | 0.0118 | 0.0121 | 0.0123 | **387.57x** |
| `build compiler/wonc/main.won` | `wonc0` (`--no-cache`) | 7.3954 | 7.5593 | 7.8042 | 1.00x |
| `build compiler/wonc/main.won` | `wonc2` (WON + C11) | 1.5109 | 1.5362 | 1.5611 | **4.92x** |

## Conclusion

The self-hosted `wonc2` native compiler strictly exceeds `wonc0` throughput on both semantic verification (`check`) and full native C11+Clang compilation (`build`).
