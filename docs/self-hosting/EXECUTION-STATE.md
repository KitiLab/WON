# WON Self-Hosting Execution State

> **Last Updated**: 2026-12-13 (post-WP13 — Phase 2 Closed)
> **Self-Hosted Compiler (`wonc`)**: `compiler/wonc/` — **8,513** WON lines across **17** files (`lexer`, `ast`, `parser`, `types`, `symbols`, `checker`, `cfg`, `borrow`, `drop`, `tir`, `codegen/c11`, `bindgen`, `cache`, `modules/loader`, `diagnostics`, `toolchain/driver`, `main`).
> **Reference Oracle (`wonc0`)**: `compiler/poc/` — untouched (read-only oracle per ADR-010; awaiting explicit owner approval before `tools/retire_go.sh`).

## Work Package Status

| WP | Scope | Status | Verification Evidence |
|---|---|---|---|
| WP0 | Environment & baseline snapshot | `IMPLEMENTED` | `docs/self-hosting/BASELINE-2026-12-13.md` |
| WP1 | Truth audit ledger & fail-closed ownership gating | `IMPLEMENTED` | `docs/self-hosting/GO-REMOVAL-LEDGER.md`, `WON-OWN-000` gate |
| WP2 | Go-free differential test harness | `IMPLEMENTED` | `tools/diff_harness.py`, `tests/golden/diff_baseline.json` |
| WP3 | `types` + `symbols` port | `IMPLEMENTED` | `tests/golden/types_and_symbols` (29 assertions, native + ASan+UBSan) |
| WP4 | Core semantic `checker` + 128-bit literal bounds | `IMPLEMENTED` | `tests/golden/checker` (24 assertions, native + ASan+UBSan) |
| WP5 | Place-based Ownership CFG (`cfg.won`) | `IMPLEMENTED` | `tests/golden/cfg` (24 assertions, native + ASan+UBSan) |
| WP6 | Borrow checker / NLL + Move/Init DFA (`borrow.won`) | `IMPLEMENTED` | `tests/golden/borrow` (17 assertions, `WON-MEM-001/003/004/005/006/008/010`) |
| WP7 | Deterministic Drop elaboration + `DropFlag` (`drop.won`) | `IMPLEMENTED` | `tests/golden/drop` (10 assertions, LIFO + `OpCondDrop`) |
| WP8 | CFG+Drop-lowered TIR + structural verifier (`tir.won`) | `IMPLEMENTED` | `tests/golden/tir` (9 assertions, `WON-INT-001..004`, zero-bypass Stage 2==3) |
| WP9 | `codegen/c11` L2 ABI layout + `_Static_assert` + `WON-GEN-002` | `IMPLEMENTED` | `tests/golden/codegen` (9 assertions, 22 `_Static_assert`s compiled by `cc`) |
| WP10 | `bindgen` FFI contracts (`WON-FFI-001..004`) + `wonc bindings` | `IMPLEMENTED` | `tests/golden/bindgen` (12 assertions, `wonc bindings` CLI verified) |
| WP11 | `cache` pure-WON SHA-256 + `WON-MOD-001` + frontend/CLI parity | `IMPLEMENTED` | `tests/golden/cache_and_frontend` (8 assertions, FIPS 180-4 SHA-256, `wonc parse`/`query`, diff 18/47 exact matches / 0 regressions) |
| WP12 | Frontend, semantic, module & C11 differential parity closure | `IMPLEMENTED` | `tests/golden/wp12_parity` (17 assertions), diff 35/47 exact matches (+17), 30/30 invalid spec exact matches, 46/47 check parity, strict Clang 10/10 + `wonc2.won.c` exit=0 (`docs/self-hosting/DIFF-REPORT-WP12.md`) |
| WP13 | Full C11 codegen parity (`0 BUILD_MISMATCH`), `47/47` check parity & Phase 2 closure | `IMPLEMENTED` | `tests/golden/wp13_codegen_parity` (7 assertions), diff 36/47 exact matches, **47/47 (100%) `wonc check` parity**, **0 `BUILD_MISMATCH`**, strict Clang 11/11 + `wonc2.won.c` + 5/5 spec/example targets exit=0 (`docs/self-hosting/DIFF-REPORT-WP13.md`) |
| WP14 | Go oracle retirement (`tools/retire_go.sh`) & Phase 3 roadmap | `PLANNED` | Blocked only on explicit owner retirement approval; all technical self-hosting parity gates satisfied |

## Current Verified Metrics (Phase 2 Closed)
- **Stage 1 → Stage 2 → Stage 3 Convergence**: Bit-identical C11 **without** `--allow-unverified-ownership` (`sha256=3a56bf7670e1e8b1d81d3341d7439de12a6c92eef617d0ab46bca6c91f3f3989`).
- **Go-Free Golden Suites**: **11/11 suites, 166/166 assertions PASS** (native + ASan+UBSan + strict Clang `-Werror=int-conversion -Werror=incompatible-pointer-types -Werror=implicit-function-declaration`).
- **Differential Harness**: **36/47 exact matches**, **47/47 (100%) `wonc check` parity** (every `rc`, diagnostic code, and `line:col` matches `wonc0`), **30/30 invalid spec 100% exact**, **0 `BUILD_MISMATCH`** (all 11 passing valid/example files compile natively with both `wonc0` and `wonc`; remaining 11 `KNOWN_GAP` entries are expected C11 formatting differences), **0 regressions** (`docs/self-hosting/DIFF-REPORT-WP13.md`).
- **Phase 2 End-to-End Applications (Self-Hosted `wonc`)**: `examples/phase2_apps/multi_mod_app/main.won`, `examples/phase2_apps/sqlite_app/main.won`, `examples/zlib_compression.won`, and `examples/ffi_buffer/main.won` all compile and execute natively with `wonc`.
- **Self-Hosted Ownership Flags**: `ownership_checked=true`, `drop_elaborated=true`, `tir_verified=true` on `compiler/wonc/main.won`.
