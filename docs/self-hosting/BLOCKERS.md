# WON Self-Hosting Blockers Ledger

> **Last Updated**: 2026-12-13 (post-WP13 — Phase 2 Closed)

## Resolved Blockers

- **BLK-001 (Resolved in WP6–WP8)**: Self-hosted `wonc` previously required `--allow-unverified-ownership` because `borrow`, `drop`, and CFG-backed `tir` were unported. Now `wonc1` and `wonc2` self-compile `compiler/wonc/main.won` with full `borrow` + `drop` + `tir` verification enabled (`ownership_checked=true`, `drop_elaborated=true`, `tir_verified=true`) and bit-identical Stage 2==3 C11 output.
- **BLK-002 (Resolved in WP9)**: L2 ABI struct layout verification (`_Static_assert`) and `WON-GEN-002` fail-closed 128-bit C11 gating are implemented in `compiler/wonc/codegen/c11.won`.
- **BLK-003 (Resolved in WP10)**: FFI contract validation (`WON-FFI-001..004`, Fail-Closed `FFIUnknown`) and `wonc bindings` are implemented in `compiler/wonc/bindgen/bindgen.won`.
- **BLK-004 (Resolved in WP11)**: Pure-WON FIPS 180-4 SHA-256 target-aware cache key (`compiler/wonc/cache/cache.won`) and `WON-MOD-001` import cycle detection are implemented.
- **BLK-005 (Resolved in WP4)**: 128-bit decimal literal range checking (`fits_decimal_literal`) implemented in `compiler/wonc/types/types.won`.
- **BLK-006 (Resolved in WP12–WP13)**: Closed all frontend, semantic, module, and C11 build parity gaps against `wonc0`. `tools/diff_harness.py` now achieves **47/47 (100%) `wonc check` parity**, **30/30 invalid spec exact matches**, **0 `BUILD_MISMATCH`**, and **36/47 exact matches** (`docs/self-hosting/DIFF-REPORT-WP13.md`); the remaining 11 `KNOWN_GAP` entries are expected C11 formatting differences between Go and WON emitters, with all 11 targets compiling and running natively under both GCC and strict Clang.

## Remaining Open Items (Post-Phase 2 / WP14)

- **GOV-001 (Owner Approval Required — Non-Technical)**: Retiring `compiler/poc/` and switching `.github/workflows/ci.yml` to pure-WON CI via `tools/retire_go.sh` awaits explicit owner approval. Zero technical blockers remain for Phase 2 closure.
