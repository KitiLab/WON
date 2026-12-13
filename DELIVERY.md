# WON Self-Hosting Delivery Summary (WP0–WP11)

> **Date**: 2026-12-13
> **Self-Hosted Compiler**: `compiler/wonc/` (**7,360** WON lines across **17** files)
> **Reference Oracle**: `compiler/poc/` (untouched, read-only)

## Completed Milestones
- **WP0–WP3**: Environment baseline, truth-audit ledger, Go-free differential harness (`tools/diff_harness.py`), and `types` + `symbols` port (29 golden assertions).
- **WP4**: Core semantic `checker` + 128-bit literal bounds + member tables (24 golden assertions).
- **WP5**: Place-based Ownership CFG (`compiler/wonc/cfg/cfg.won`, 23 `OpKind`s, `place_overlaps`, 24 golden assertions).
- **WP6**: Borrow checker / NLL + Move/Init DFA (`compiler/wonc/borrow/borrow.won`, `WON-MEM-001/003/004/005/006/008/010`, two-phase call-arg borrows, 17 golden assertions).
- **WP7**: Deterministic LIFO Drop elaboration + conditional `DropFlag` synthesis (`compiler/wonc/drop/drop.won`, 10 golden assertions).
- **WP8**: CFG+Drop-lowered TIR + 5-rule structural verifier (`compiler/wonc/tir/tir.won`, `WON-INT-001..004`, `WON-OWN-000`, `--dump-tir`, zero-bypass Stage 1→2→3 convergence, 9 golden assertions).
- **WP9**: L2 LP64 struct layout calculator + `_Static_assert` emission (22 structs verified by `cc -std=c11` in `wonc` itself) + `WON-GEN-002` fail-closed 128-bit gate (9 golden assertions).
- **WP10**: Fail-Closed FFI contract catalog (`compiler/wonc/bindgen/bindgen.won`, `WON-FFI-001..004`, header FNV-1a fingerprint) + `wonc bindings` CLI (12 golden assertions).
- **WP11**: Pure-WON FIPS 180-4 SHA-256 + target-aware cache key (`compiler/wonc/cache/cache.won`), `WON-MOD-001` circular import detection, `WON-LEX-004`/`WON-SYN-001`/`WON-SYN-003` frontend parity, `wonc parse` & `wonc query --format=json` CLI (8 golden assertions; differential harness **18/47 exact matches**, **0 regressions**).

## Verification Gate
Run the complete 7-gate verification suite locally:

```bash
bash tools/verify_all.sh
```
