# Phase 3 Performance Benchmarks (ADR-005)

Date: 2026-12-08 (Audited: 2026-12-13)
Methodology: [ADR-005](../decisions/ADR-005-public-benchmark-methodology.md) (5 warm-ups, 30 measured runs, correctness assertions before accepting timings)
Host: `Darwin 25.6.0 x86_64`, `Intel(R) Core(TM) i5-10210U CPU @ 1.60GHz`, `Apple clang version 21.0.0`, `wonc2` (`--release` = `-O3`)
Raw JSON: [phase3-baseline.json](phase3-baseline.json)

## Runtime Workloads (`C -O3` vs `WON --release`)

| Workload | Language / Flag | Median (ms) | IQR (ms) | p99 (ms) | Mean (ms) | StdDev (ms) | Binary (B) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| `fib(28)` | `C (clang -O3)` | 6.0941 | 0.2648 | 7.0328 | 6.1661 | 0.3096 | 4304 |
| `fib(28)` | `WON (wonc --release)` | 6.1558 | 0.1928 | 6.9475 | 6.2146 | 0.2614 | 4304 |
| `loop_5m` | `C (clang -O3)` | 4.8339 | 0.1966 | 5.3672 | 4.8856 | 0.2335 | 4272 |
| `loop_5m` | `WON (wonc --release)` | 4.8586 | 0.3116 | 5.5386 | 4.9326 | 0.2785 | 4272 |

## Compiler Throughput (`wonc0` Go vs `wonc2` WON) — INVALID FOR PARITY

> [!NOTE]
> The earlier 2026-12-07 compiler throughput comparison (`wonc2 check` `0.0121s` vs `wonc0` `4.6896s`, and `wonc2 build` `1.5362s` vs `wonc0` `7.5593s`) has been flagged as **non-equivalent and invalid for parity** because `wonc2` did not perform full type checking, ownership CFG, NLL borrow checking, drop elaboration, or TIR lowering/verification. See [COMPILER-PERFORMANCE-PARITY.md](../self-hosting/COMPILER-PERFORMANCE-PARITY.md) and [GO-REMOVAL-LEDGER.md](../self-hosting/GO-REMOVAL-LEDGER.md).
