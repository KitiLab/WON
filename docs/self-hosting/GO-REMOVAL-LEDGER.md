# Go Retirement & Self-Hosting Truth Audit Ledger

> **Audit Date**: 2026-12-13 (post-WP11)
> **Reference Oracle (`wonc0`)**: `compiler/poc/` (Go — read-only oracle; NOT retired until WP12 closes remaining 29/47 differential gaps).
> **Self-Hosted Compiler (`wonc`)**: `compiler/wonc/` — **7,360** WON lines across **17** files.

## Subsystem Parity Matrix

| Subsystem | Go Oracle (`compiler/poc/`) | Self-Hosted (`compiler/wonc/`) | Status | Notes |
|---|---|---|---|---|
| `lexer` | `internal/lexer/` | `lexer/lexer.won` | `IMPLEMENTED` | UTF-8 `WON-LEX-004` exact line/col, `WON-SYN-001` tab indent, `WON-SYN-003` dedent, `0x`/`0o`/`0b` literals |
| `ast` + `parser` | `internal/ast/`, `internal/parser/` | `ast/ast.won`, `parser/parser.won` | `EXPERIMENTAL` | Core WON grammar + spans; remaining spec-syntax edge cases tracked in `DIFF-REPORT-WP11.md` |
| `types` + `symbols` | `internal/types/`, `internal/symbols/` | `types/types.won`, `symbols/symbols.won` | `IMPLEMENTED` | Interned types, 128-bit literal bounds, member tables (29 golden assertions) |
| `checker` | `internal/checker/` | `checker/checker.won` | `IMPLEMENTED` | Type/mutability/unsized/FFI-unsafe checks (24 golden assertions) |
| `cfg` | `internal/cfg/` | `cfg/cfg.won` | `IMPLEMENTED` | Place-based Ownership CFG, 23 `OpKind`s, `place_overlaps` (24 golden assertions) |
| `borrow` | `internal/borrow/` | `borrow/borrow.won` | `IMPLEMENTED` | Move/Init DFA, NLL last-use loan expiry, two-phase call-arg borrows, `WON-MEM-001/003/004/005/006/008/010` (17 golden assertions) |
| `drop` | `internal/drop/` | `drop/drop.won` | `IMPLEMENTED` | `type_needs_drop`, reverse LIFO drop order, `OpDrop`/`OpCondDrop` + `DropFlag` synthesis (10 golden assertions) |
| `tir` | `internal/tir/` | `tir/tir.won` | `IMPLEMENTED` | CFG+Drop-lowered TIR + 5-rule structural verifier (`WON-INT-001..004`, `WON-OWN-000`, 9 golden assertions) |
| `codegen/c11` | `internal/codegen/c11/` | `codegen/c11.won` | `IMPLEMENTED` | L2 LP64 struct layout calculator, `_Static_assert` emission (22 verified in `wonc` itself), `WON-GEN-002` 128-bit fail-closed gate (9 golden assertions) |
| `bindgen` | `internal/bindgen/` | `bindgen/bindgen.won` | `IMPLEMENTED` | Fail-Closed FFI contract catalog (`WON-FFI-001..004`), header FNV-1a fingerprinting, `wonc bindings` CLI (12 golden assertions) |
| `cache` | `internal/cache/` | `cache/cache.won` | `IMPLEMENTED` | Pure-WON FIPS 180-4 SHA-256 + target-aware cache key (8 golden assertions) |
| `modules` | `internal/module/` | `modules/loader.won` | `IMPLEMENTED` | Recursive module loader + `WON-MOD-001` circular import detection |
| `cli` | `cmd/wonc/` | `main.won` | `IMPLEMENTED` | `version`, `parse`, `check`, `build` (`--dump-tir`, `--emit-c`), `inspect`, `query --format=json`, `bindings` |

## Go Retirement Gate (`tools/retire_go.sh`)
- **Current Decision**: **DO NOT RETIRE `compiler/poc/` YET.**
- **Reason**: All 11 compiler subsystems (WP3–WP11) are implemented and self-hosted with zero-bypass Stage 2==3 convergence and 142/142 Go-free ASan+UBSan golden assertions, but `tools/diff_harness.py` still tracks **29/47** differential gaps (mostly full language-spec surface features such as generics monomorphization in C11, string interpolation, trait/impl syntax, and multi-file examples). Closing those 29 gaps is tracked as WP12.
