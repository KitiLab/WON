# Go Reference Compiler Retirement Record (ADR-010 Criterion 10)

> **Status**: `IMPLEMENTED`
> **Date**: 2026-12-14
> **Owner Authorization**: Explicitly approved by repository owner on 2026-12-14.

## Summary

Per [ADR-010](../decisions/ADR-010-compiler-self-hosting-bootstrap-pipeline.md) Criterion 10, the Stage-0 Go reference compiler (`compiler/poc/`, 136 `.go` files) has been retired from the `KitiLab/WON` repository. WON is now **100% self-hosted** and bootstraps cold from a plain-text, auditable C11 seed (`bootstrap/seed/wonc.won.c`) with **zero Go toolchain dependency**.

## What Changed

| Item | Action |
|---|---|
| `bootstrap/seed/wonc.won.c` | Committed verified plain-text Stage-2 C11 seed (zero checked-in binaries; `file` reports ASCII C source) |
| `compiler/poc/` | Removed all 136 Go compiler source/test files (`git rm -rf compiler/poc`) |
| `benchmarks/phase0/go/` | Retained the 2 historical Phase 0 Go competitor benchmark files (`bench_native.go`, `bench_cgo.go`) used for empirical cross-language comparisons |
| `tools/verify_all.sh` | Updated to 8-gate 100% Go-free verification pipeline starting from `bootstrap/seed/wonc.won.c` |
| `.github/workflows/ci.yml` & `self-hosted-ci.yml` | Removed all `actions/setup-go` steps; CI now cold-bootstraps from `bootstrap/seed/wonc.won.c` on Linux and macOS |

## Verification Evidence

- Executed `PATH=/usr/local/bin:/usr/bin:/bin bash tools/verify_all.sh` (with **no `go` binary in `PATH`**):
  - Cold C11 seed → Stage 2 → Stage 3 bit-identical C11 convergence (`cmp -s`).
  - 18/18 golden test suites (210 assertions) PASS in both native and ASan+UBSan modes.
  - Self-hosted ASan+UBSan suite, WON CLI/LSP/AI suite, Markdown link check (0 broken links), Phase 4 security/fuzz/TSan gate, Phase 5 standalone release packager, and Phase 6 embedded Python direct `<Python.h>` gate all PASS.
