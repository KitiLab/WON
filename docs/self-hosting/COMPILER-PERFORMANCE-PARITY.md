# Compiler Throughput Benchmarks (`wonc0` vs `wonc2`) — INVALID FOR PARITY

> [!WARNING]
> **Parity Status: `NOT IMPLEMENTED` (Audit Correction, 2026-12-13).**
> The historical **"387.57x faster"** `check` speedup and **"4.92x faster"** `build` speedup recorded on 2026-12-07 are **NOT valid compiler parity measurements**.
> At the time of measurement, `compiler/wonc` (`wonc2`) performed only trivial syntactic/duplicate-name/main-param checks and emitted C11 directly from AST without running full type checking, ownership CFG, NLL borrow/provenance checking, drop elaboration, or TIR lowering/verification—whereas `wonc0` ran the complete Phase 2A–2C pipeline.
> Re-measure throughput parity only after `compiler/wonc` reaches semantic, ownership, drop, and TIR parity with `wonc0` (see [GO-REMOVAL-LEDGER.md](GO-REMOVAL-LEDGER.md)).

## Historical Raw Measurements (2026-12-07, Non-Equivalent Workloads)

Date: 2026-12-07
Host: `macos-x86_64` (macOS 26.7.3, Apple Clang 21.0.0, Go 1.27.4)
Workload: Self-hosted compiler root `compiler/wonc/main.won` (all compiler modules)
Methodology: 3 sequential runs per command via `time.perf_counter()` under identical host conditions.

| Operation | Compiler | Min (s) | Mean (s) | Max (s) | Raw Ratio (Non-Equivalent) | Parity Validity |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| `check compiler/wonc/main.won` | `wonc0` (Go — full frontend + ownership + drop + TIR) | 4.5736 | 4.6896 | 4.8446 | 1.00x | Reference baseline |
| `check compiler/wonc/main.won` | `wonc2` (WON — minimal checks only; no ownership/drop/TIR) | 0.0118 | 0.0121 | 0.0123 | 387.57x *(invalid)* | **NOT EQUIVALENT** |
| `build compiler/wonc/main.won` | `wonc0` (`--no-cache`, full pipeline + C11) | 7.3954 | 7.5593 | 7.8042 | 1.00x | Reference baseline |
| `build compiler/wonc/main.won` | `wonc2` (WON — AST-to-C11 subset, unverified ownership) | 1.5109 | 1.5362 | 1.5611 | 4.92x *(invalid)* | **NOT EQUIVALENT** |

## Honest Conclusion

These numbers only show that skipping type checking, ownership CFG, NLL borrow checking, drop elaboration, and TIR lowering is faster than executing them. ADR-010 Criterion 7 (compiler throughput parity) remains `NOT IMPLEMENTED` until `wonc` executes an equivalent analysis and lowering pipeline.
