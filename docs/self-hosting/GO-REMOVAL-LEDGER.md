# Go Retirement & Self-Hosting Truth Audit Ledger

> **Audit Date**: 2026-12-13 (post-WP13 — Phase 2 Closed)
> **Reference Oracle (`wonc0`)**: `compiler/poc/` (Go — read-only oracle; technically ready for retirement, held pending explicit owner approval).
> **Self-Hosted Compiler (`wonc`)**: `compiler/wonc/` — **8,513** WON lines across **17** files.

## Subsystem Parity Matrix

| Subsystem | Go Oracle (`compiler/poc/`) | Self-Hosted (`compiler/wonc/`) | Status | Notes |
|---|---|---|---|---|
| `lexer` | `internal/lexer/` | `lexer/lexer.won` | `IMPLEMENTED` | UTF-8 `WON-LEX-004` exact line/col, `WON-SYN-001` tab indent, `WON-SYN-003` dedent, `0x`/`0o`/`0b` literals, float literals |
| `ast` + `parser` | `internal/ast/`, `internal/parser/` | `ast/ast.won`, `parser/parser.won` | `IMPLEMENTED` | Full Phase 2 WON grammar (`impl` + `&self`, payload enums, fixed arrays `[T; N]`, `for-in`, `?`, `unsafe:` exprs, `match`), 30/30 invalid spec diagnostic parity |
| `types` + `symbols` | `internal/types/`, `internal/symbols/` | `types/types.won`, `symbols/symbols.won` | `IMPLEMENTED` | Interned types, 128-bit literal bounds, member tables (29 golden assertions) |
| `checker` | `internal/checker/` | `checker/checker.won` | `IMPLEMENTED` | Type/mutability/unsized/FFI-unsafe/exhaustiveness/concurrency checks (24 + 17 golden assertions), 47/47 `wonc check` parity |
| `cfg` | `internal/cfg/` | `cfg/cfg.won` | `IMPLEMENTED` | Place-based Ownership CFG, 23 `OpKind`s, `place_overlaps` (24 golden assertions) |
| `borrow` | `internal/borrow/` | `borrow/borrow.won` | `IMPLEMENTED` | Move/Init DFA, NLL last-use loan expiry, two-phase call-arg borrows, `WON-MEM-001/003/004/005/006/008/010` (17 golden assertions) |
| `drop` | `internal/drop/` | `drop/drop.won` | `IMPLEMENTED` | `type_needs_drop`, reverse LIFO drop order, `OpDrop`/`OpCondDrop` + `DropFlag` synthesis (10 golden assertions) |
| `tir` | `internal/tir/` | `tir/tir.won` | `IMPLEMENTED` | CFG+Drop-lowered TIR + structural verifier (`WON-INT-001..004`, `WON-OWN-000`, tail-if return check, 9 golden assertions) |
| `codegen/c11` | `internal/codegen/c11/` | `codegen/c11.won` | `IMPLEMENTED` | L2 LP64 struct layout calculator, `_Static_assert` emission (22 verified in `wonc`), `WON-GEN-002` 128-bit gate, `Result`/`Option`/`?`, fixed arrays/slices/`for-in`, `impl &self`, payload enums, `0 BUILD_MISMATCH`, strict Clang exit=0 across all 11 golden suites + `wonc2.won.c` |
| `bindgen` | `internal/bindgen/` | `bindgen/bindgen.won` | `IMPLEMENTED` | Fail-Closed FFI contract catalog (`WON-FFI-001..004`), header FNV-1a fingerprinting, `wonc bindings` CLI (12 golden assertions) |
| `cache` | `internal/cache/` | `cache/cache.won` | `IMPLEMENTED` | Pure-WON FIPS 180-4 SHA-256 + target-aware cache key (8 golden assertions) |
| `modules` | `internal/module/` | `modules/loader.won` | `IMPLEMENTED` | Recursive module loader, entry line-offset & first-code-line tracking, `WON-MOD-001` circular import detection |
| `cli` | `cmd/wonc/` | `main.won` | `IMPLEMENTED` | `version`, `parse`, `check`, `build` (`--dump-tir`, `--emit-c`), `inspect`, `query --format=json`, `bindings` |

## Go Retirement Gate (`tools/retire_go.sh`)
- **Technical Readiness**: **READY.** All 13 compiler subsystems are `IMPLEMENTED` in `compiler/wonc/`, Stage 2 == Stage 3 bit-identical C11 convergence passes with zero bypass, **11/11** Go-free ASan+UBSan+strict-Clang golden suites (**166/166 assertions**) pass, `tools/diff_harness.py` achieves **47/47 (100%) `wonc check` parity**, **30/30 invalid spec exact matches**, and **0 `BUILD_MISMATCH`** (`docs/self-hosting/DIFF-REPORT-WP13.md`).
- **Governance Hold**: `compiler/poc/` and `.github/workflows/ci.yml` remain untouched until explicit owner approval to run `tools/retire_go.sh` in WP14.
