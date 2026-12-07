# WON Phase 2 — Requirements & Verification Matrix (WP0)

> **Baseline HEAD**: `8397d4e351ecb427c5f4e77843425d7b03b312a3`  
> **Classification Legend**: `IMPLEMENTED_VERIFIED` · `IMPLEMENTED_AWAITING_VERIFICATION` · `PARTIALLY_IMPLEMENTED` · `NOT_IMPLEMENTED` · `DEFERRED` · `REQUIRES_OWNER_DECISION`

| # | Phase 2 Requirement | Status | Evidence / Gap |
|---|---|---|---|
| 1 | Lexer, parser & semantic analysis | `IMPLEMENTED_VERIFIED` | `internal/{lexer,parser,symbols,types,checker}`; Linux CI `47820074996` |
| 2 | Type checker & local type inference | `IMPLEMENTED_VERIFIED` | `internal/checker`; 141 tests pass |
| 3 | Ownership, borrow, init, NLL, provenance & Drop | `IMPLEMENTED_VERIFIED` | `internal/{cfg,borrow,drop}`; 265 borrow tests + drop tests pass |
| 4 | Backend-neutral typed IR & verifier | `IMPLEMENTED_VERIFIED` | `internal/tir`, `internal/tir/lower`, `tir.Verify` |
| 5 | Native runtime (`String`, `&str`, ADTs, `&[T]`, ZST, Drop) | `IMPLEMENTED_VERIFIED` (Linux) | `internal/codegen/c11`; Linux GCC/Clang ASan+UBSan pass (`47820074996`) |
| 6 | C11 source gen & compiler integration | `PARTIALLY_IMPLEMENTED` | Linux x86_64 `IMPLEMENTED_VERIFIED`; `macos-x86_64` & `macos-arm64` `NOT_IMPLEMENTED` (`DefaultLinuxX86_64` hard-gated) |
| 7 | Bounded generic instantiation & monomorphization | `NOT_IMPLEMENTED` | `backend_caps.go` & `c11/capabilities.go` gate `GenericParams` (`WON-GEN-002`); needed for WP3 |
| 8 | Multi-file module system | `NOT_IMPLEMENTED` | `ModuleImports` / `ModuleDecl` gated (`WON-GEN-002`); `modules-and-visibility.md` is `SPECIFIED` (WP4) |
| 9 | Module cache & incremental compilation | `NOT_IMPLEMENTED` | Only header AST SHA-256 cache exists (`internal/bindgen`); project module cache missing (WP5) |
| 10 | Target-aware C header bindings & FFI contracts | `PARTIALLY_IMPLEMENTED` | Linux `/usr/include/zlib.h` `IMPLEMENTED_VERIFIED`; hardcoded Linux path, no target-aware SDK/triple cache, no SQLite E2E (WP6) |
| 11 | Fail-closed target capability gates | `IMPLEMENTED_VERIFIED` | `WON-GEN-002`, `WON-INT-001`, `WON-SEM-010`, `WON-MEM-*` |
| 12 | Structured diagnostics & query foundations | `PARTIALLY_IMPLEMENTED` | `--format=json`, `--dump-tir`, `wonc check` exist; module/target/query inspection needs WP7 completion |
| 13 | Phase 2C.4.4 slice verification closure | `IMPLEMENTED_AWAITING_VERIFICATION` | `slice_param_test.go` & `slice_return_test.go` pass; design doc & roadmap need WP1 reconciliation |
| 14 | Real non-trivial multi-platform applications (3 classes) | `NOT_IMPLEMENTED` | Only `examples/zlib_compression.won` exists; multi-module utility & SQLite app missing (WP8) |
| 15 | Multi-target performance baselines | `PARTIALLY_IMPLEMENTED` | `benchmarks/phase0/` Linux-only baseline exists; Phase 2 & macOS baselines missing (WP9) |
| 16 | Three-target CI (`ubuntu-26.04`, `macos-26-intel`, `macos-26`) | `NOT_IMPLEMENTED` | Only `ubuntu-latest` in `.github/workflows/ci.yml` (WP10) |
| 17 | Deferred Phase 3+ items (`Vec`, traits, `impl Drop`, `@repr(C)`, concurrency) | `DEFERRED` | Explicitly out of Phase 2 scope per `ADR-008`, `ADR-012`, `OWNER-APPROVAL-SLICE-D2.2` |
