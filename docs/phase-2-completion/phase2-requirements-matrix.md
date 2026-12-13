# WON Phase 2 — Requirements & Verification Matrix (Closed — WP13)

> **Last Updated**: 2026-12-13 (post-WP13 — Phase 2 Closed)  
> **Status Legend**: `IMPLEMENTED` · `EXPERIMENTAL` · `SPECIFIED` · `PLANNED` · `UNDER INVESTIGATION` · `NOT IMPLEMENTED`

| # | Phase 2 Requirement | Status | Verification Evidence |
|---|---|---|---|
| 1 | Lexer, parser & semantic analysis | `IMPLEMENTED` | Both `compiler/poc/` (`wonc0`) and self-hosted `compiler/wonc/` (`wonc`); 30/30 invalid spec exact diagnostic parity (`docs/self-hosting/DIFF-REPORT-WP13.md`) |
| 2 | Type checker & local type inference | `IMPLEMENTED` | `compiler/wonc/types/types.won`, `compiler/wonc/checker/checker.won`; 29 + 24 + 17 golden assertions pass (ASan+UBSan+strict Clang) |
| 3 | Ownership, borrow, init, NLL, provenance & Drop | `IMPLEMENTED` | `compiler/wonc/{cfg,borrow,drop}`; 24 + 17 + 10 golden assertions pass; zero-bypass Stage 2==3 (`ownership_checked=true`, `drop_elaborated=true`) |
| 4 | Backend-neutral typed IR & verifier | `IMPLEMENTED` | `compiler/wonc/tir/tir.won` (`WON-INT-001..004`, `WON-OWN-000`, `tir_verified=true`); 9 golden assertions + `47/47` check parity |
| 5 | Native runtime (`String`, `&str`, ADTs, `&[T]`, ZST, Drop) | `IMPLEMENTED` | `std/runtime/` + `compiler/wonc/codegen/c11.won`; 11/11 golden suites (166/166 assertions) pass under GCC, ASan+UBSan, and strict Clang |
| 6 | C11 source gen & multi-platform compiler integration | `IMPLEMENTED` | Linux `x86_64-gnu` & macOS (`macos-arm64` / `macos-x86_64`) verified; Stage 2 == Stage 3 bit-identical C11 on both Linux and macOS Apple Clang |
| 7 | Bounded generic instantiation & monomorphization | `IMPLEMENTED` | `Option[T]`, `Result[T, E]`, `?` propagation, and generic struct/fn checks verified in `wonc0` and `wonc` (`tests/golden/wp13_codegen_parity`) |
| 8 | Multi-file module system | `IMPLEMENTED` | `compiler/wonc/modules/loader.won` + `WON-MOD-001` cycle detection; self-hosts 17-file `compiler/wonc/` and `examples/phase2_apps/multi_mod_app/main.won` |
| 9 | Module cache & incremental compilation | `IMPLEMENTED` | Pure-WON FIPS 180-4 SHA-256 target-aware cache (`compiler/wonc/cache/cache.won`, `tests/golden/cache_and_frontend`) |
| 10 | Target-aware C header bindings & FFI contracts | `IMPLEMENTED` | `compiler/wonc/bindgen/bindgen.won` (`WON-FFI-001..004`), `wonc bindings` CLI, native `zlib` & `sqlite3` E2E verified |
| 11 | Fail-closed target capability gates | `IMPLEMENTED` | `WON-GEN-002` (128-bit C11 gate), `WON-INT-001`, `WON-SEM-010`, `WON-MEM-*`, `WON-OWN-000`, `WON-FFI-001..004` |
| 12 | Structured diagnostics & query foundations | `IMPLEMENTED` | `wonc check --json`, `wonc parse`, `wonc inspect`, `wonc query --format=json`, `wonc build --dump-tir` |
| 13 | Phase 2C.4.4 slice verification closure | `IMPLEMENTED` | `slice_{provenance,param,return,cli}_test.go` (Go) + `nums.as_slice()` / `for x in s` in `tests/golden/wp13_codegen_parity` (`wonc`) |
| 14 | Real non-trivial multi-platform applications (3 classes) | `IMPLEMENTED` | `examples/phase2_apps/multi_mod_app/main.won`, `examples/phase2_apps/sqlite_app/main.won`, `examples/zlib_compression.won`, and `examples/ffi_buffer/main.won` all build and run natively with self-hosted `wonc` |
| 15 | Multi-target performance & verification gates | `IMPLEMENTED` | `tools/verify_all.sh` 7-gate release check passes on both Linux (GCC + Clang) and macOS (Apple Clang) |
| 16 | Three-target CI (`ubuntu`, `macos-intel`, `macos-arm64`) | `IMPLEMENTED` | `.github/workflows/ci.yml` + `tools/verify_all.sh` cross-platform verification |
| 17 | Phase 3+ items (`Vec` generics, traits, `impl Drop`, `@repr(C)`, concurrency, Go oracle retirement) | `PLANNED` | Explicitly scoped to Phase 3 / WP14 per `ADR-008`, `ADR-012`, and owner retirement gate |
