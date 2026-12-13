# WON Phase 3 Performance Benchmarks (ADR-005)

Date: 2026-12-13  
Methodology: [ADR-005](../decisions/ADR-005-public-benchmark-methodology.md) — 5 warmups, 30 measured runs, correctness asserted on every run, raw JSON archived in [phase3-baseline.json](phase3-baseline.json).  
Host: Linux x86_64 (`gcc 12.2.0`), self-hosted Stage 2 `wonc` (`--release` / `-O3`).

## Measured Results (`wonc --release` vs `C -O3`)

| Workload | `C -O3` Median | `WON --release` Median | `WON` IQR | `WON` p99 | Ratio (`WON / C`) |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `fib_28` | `0.8261 ms` | `0.8108 ms` | `0.0267 ms` | `0.8570 ms` | `0.98x` (parity) |
| `loop_5m` | `0.3096 ms` | `0.2838 ms` | `0.0127 ms` | `0.3877 ms` | `0.92x` (parity) |

Binary sizes: `fib_28` `15,872 B` (WON) vs `15,864 B` (C); `loop_5m` `15,848 B` (WON) vs `15,840 B` (C).
