# WON Self-Hosting Execution State

> **Last Updated**: 2026-12-13 (post-WP11)
> **Self-Hosted Compiler (`wonc`)**: `compiler/wonc/` — **7,360** WON lines across **17** files (`lexer`, `ast`, `parser`, `types`, `symbols`, `checker`, `cfg`, `borrow`, `drop`, `tir`, `codegen/c11`, `bindgen`, `cache`, `modules/loader`, `diagnostics`, `toolchain/driver`, `main`).
> **Reference Oracle (`wonc0`)**: `compiler/poc/` — untouched (read-only oracle per ADR-010).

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
| WP12 | Full 47/47 differential parity & Go oracle retirement (`retire_go.sh`) | `PLANNED` | 29 remaining differential gaps tracked in `docs/self-hosting/DIFF-REPORT-WP11.md` |

## Current Verified Metrics
- **Stage 1 → Stage 2 → Stage 3 Convergence**: Bit-identical C11 **without** `--allow-unverified-ownership` (`sha256=be030d83d7b2f26347058c29acf3e2ff9ecad2ae67e533232330d7a68da900d0`).
- **Go-Free Golden Suites**: **9/9 suites, 142/142 assertions PASS** (native + ASan+UBSan).
- **Differential Harness**: **18/47 exact matches** (+17 over WP2 baseline of 1/47), **0 regressions** (`docs/self-hosting/DIFF-REPORT-WP11.md`).
- **Self-Hosted Ownership Flags**: `ownership_checked=true`, `drop_elaborated=true`, `tir_verified=true` on `compiler/wonc/main.won`.
