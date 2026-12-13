# WON Self-Hosting Blockers Ledger

> **Last Updated**: 2026-12-13 (post-WP11)

## Resolved Blockers

- **BLK-001 (Resolved in WP6–WP8)**: Self-hosted `wonc` previously required `--allow-unverified-ownership` because `borrow`, `drop`, and CFG-backed `tir` were unported. Now `wonc1` and `wonc2` self-compile `compiler/wonc/main.won` with full `borrow` + `drop` + `tir` verification enabled (`ownership_checked=true`, `drop_elaborated=true`, `tir_verified=true`) and bit-identical Stage 2==3 C11 output.
- **BLK-002 (Resolved in WP9)**: L2 ABI struct layout verification (`_Static_assert`) and `WON-GEN-002` fail-closed 128-bit C11 gating are now implemented in `compiler/wonc/codegen/c11.won`.
- **BLK-003 (Resolved in WP10)**: FFI contract validation (`WON-FFI-001..004`, Fail-Closed `FFIUnknown`) and `wonc bindings` are implemented in `compiler/wonc/bindgen/bindgen.won`.
- **BLK-004 (Resolved in WP11)**: Pure-WON FIPS 180-4 SHA-256 target-aware cache key (`compiler/wonc/cache/cache.won`) and `WON-MOD-001` import cycle detection are implemented.
- **BLK-005 (Resolved in WP4)**: 128-bit decimal literal range checking (`fits_decimal_literal`) implemented in `compiler/wonc/types/types.won`.

## Remaining Open Blockers (WP12 — Before Retiring `compiler/poc/`)

- **BLK-006 (`OPEN`)**: 29/47 differential gaps remain in `docs/self-hosting/DIFF-REPORT-WP11.md`, primarily full language-spec surface syntax/features (`impl`/traits, string interpolation `{expr}`, generic monomorphization in `c11.won`, full `match` payload patterns, and remaining `WON-SYN-002/004/007/008/009` parser diagnostic code alignment).
