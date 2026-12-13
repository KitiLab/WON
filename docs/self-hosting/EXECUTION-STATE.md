# WON Self-Hosting Campaign — Execution State

> **Last Updated**: 2026-12-13  
> **Overall Self-Hosted Status**: `EXPERIMENTAL` (bootstrap Stage 1–3 converges on compiler subset; full semantic/ownership/borrow/drop/TIR/C11/bindgen parity with `wonc0` is `NOT IMPLEMENTED`)  
> **Go Retirement Gate (ADR-010 Criterion 10)**: `PLANNED` (NOT ready; `compiler/poc/` and `.github/workflows/ci.yml` preserved)

---

## Work Package Status Matrix

| Work Package | Scope | Status | Evidence |
| :--- | :--- | :--- | :--- |
| **WP0** | Environment & baseline verification (`wonc0` build/vet/test, Stage 1–3 convergence, CLI + self-hosted suites) | `IMPLEMENTED` (DONE-VERIFIED) | [BASELINE-2026-12-13.md](BASELINE-2026-12-13.md): `go test` 257 PASS / 0 FAIL / 1 SKIP; Stage 2==3 bit-identical |
| **WP1** | Truth audit, `GO-REMOVAL-LEDGER.md`, fix false `ownership_checked`/`drop_elaborated` flags + fail-closed `WON-OWN-000` build gate, sync `README.md` & benchmark docs | `IMPLEMENTED` (DONE-VERIFIED) | [GO-REMOVAL-LEDGER.md](GO-REMOVAL-LEDGER.md), `tools/run_selfhosted_tests.py --asan` (+3 regression tests PASS), `0` broken links |
| **WP2** | Go-free differential test harness (`wonc0` vs self-built `wonc` across `tests/language-spec/{valid,invalid}` and `examples/`) | `IMPLEMENTED` (DONE-VERIFIED) | `tools/diff_harness.py`, `tests/golden/diff_baseline.json`, [DIFF-REPORT-WP2.md](DIFF-REPORT-WP2.md): 47 files tested, 0 regressions vs baseline |
| **WP3 (`types` + `symbols`)** | Port canonical interned `TypeContext` (`compiler/wonc/types/types.won`) & hierarchical `SymbolTable` (`compiler/wonc/symbols/symbols.won`), wire into `checker.won`, add Go-free golden suite | `IMPLEMENTED` (DONE-VERIFIED) | Stage 2==3 converged (`cmp` exit 0), `tests/golden/types_and_symbols` 29/29 PASS (native + ASan+UBSan), diff harness 4 exact matches (+3) / 0 regressions, [DIFF-REPORT-WP3.md](DIFF-REPORT-WP3.md) |
| **WP4 (`checker` core)** | 3-pass semantic checker, bidirectional `infer_expr`, `WON-NAM-001/002/003`, `WON-MUT-001`, `WON-TYP-001/002/003/006`, `WON-SEC-001/002`, `WON-ADT-001/002/004`, `WON-MAT-001/003`, `WON-ERR-001`, 128-bit literal bounds (`BLK-005` resolved) | `IMPLEMENTED` (CORE DONE-VERIFIED; ~45% full parity) | Stage 2==3 converged (`cmp` exit 0), `tests/golden/checker` 24/24 + `types_and_symbols` 29/29 PASS (native + ASan+UBSan), diff harness **14 exact matches (+10)** / 0 regressions, [DIFF-REPORT-WP4.md](DIFF-REPORT-WP4.md); `ownership_checked=false` & `drop_elaborated=false` preserved |
| **WP5 (`cfg` core)** | Place-based Ownership CFG (`compiler/wonc/cfg/cfg.won`, 1,241 LoC): `Place` projections/overlaps, 23 `OpKind`s, 5 `TermKind`s, AST->CFG builder wired into `main.won` | `IMPLEMENTED` (CORE DONE-VERIFIED; ~55% full parity) | Stage 2==3 converged (`cmp` exit 0), `tests/golden/cfg` 24/24 PASS (77/77 total golden assertions, native + ASan+UBSan), diff harness 14/47 exact matches / 0 regressions; `ownership_checked=false` & `drop_elaborated=false` preserved |
| **WP6 (`borrow`/NLL + provenance)** | Definite-init/move DFA, NLL borrow checker, Tarjan SCC provenance (`internal/borrow`, 5,124 Go LoC) | `NOT IMPLEMENTED` (NOT STARTED) | Logged in [GO-REMOVAL-LEDGER.md](GO-REMOVAL-LEDGER.md) |
| **WP7 (`drop`)** | Deterministic Drop Elaboration & `DropFlag` synthesis (`internal/drop`, 2,388 Go LoC) | `NOT IMPLEMENTED` (NOT STARTED) | Logged in [GO-REMOVAL-LEDGER.md](GO-REMOVAL-LEDGER.md) |
| **WP8 (`tir` + `tir/lower`)** | Backend-neutral TIR, frontend/drop lowering, monomorphization, independent IR verifier (`internal/tir`, 5,360 Go LoC) | `NOT IMPLEMENTED` (STUB ONLY — 2%) | `compiler/wonc/tir/tir.won` only records function stubs |
| **WP9 (`codegen/c11` full)** | Replace AST-direct `codegen/c11.won` with TIR-driven ISO C11 backend (ADR-009) | `EXPERIMENTAL` (PARTIAL — 12%) | Compiles bootstrap subset; violates ADR-009 (AST-direct) and lacks full runtime/ADT/slice/drop emission |
| **WP10 (`bindgen`)** | Clang AST JSON header ingestion & FFI ownership contracts (`internal/bindgen`, 959 Go LoC) | `NOT IMPLEMENTED` (NOT STARTED) | Logged in [GO-REMOVAL-LEDGER.md](GO-REMOVAL-LEDGER.md) |
| **WP11 (`cache` / `module` / `CLI`)** | Target-aware SHA-256 build cache, real module graph, full `wonc` CLI (`parse`/`bindings`/`query`/`--dump-tir`) | `EXPERIMENTAL` (PARTIAL — 30%) | Flat source concatenation in `loader.won`; `--no-cache` ignored; `cache` not ported |
| **WP-FINAL** | `EXECUTION-STATE.md`, `tools/retire_go.sh` (unexecuted, with `--dry-run`), `tools/verify_all.sh`, `DELIVERY.md` | `IMPLEMENTED` (DONE-VERIFIED) | `bash tools/verify_all.sh` exits 0; `bash -n tools/retire_go.sh` exits 0 |

---

## Known Blockers & Workarounds

See [BLOCKERS.md](BLOCKERS.md) for the exact `compiler/wonc` parser/codegen limitations hit during WP3 (`BLK-001` through `BLK-004`) and planned workarounds for remaining packages (`BLK-005` through `BLK-008`).

## Next Steps

1. Expand `compiler/wonc/parser/parser.won` and `compiler/wonc/codegen/c11.won` to clear `BLK-001`–`BLK-004` (bitwise ops, `match` payload binding, contextual `from`).
2. Begin WP6 (`borrow`/NLL + move/init DFA, `compiler/poc/internal/borrow`) consuming `compiler/wonc/cfg/cfg.won`.
3. Port WP5–WP11 in dependency order (`cfg` → `borrow` → `drop` → `tir` → TIR-driven `c11` → `bindgen` → `cache`/`module`/`CLI`).
4. Only after `tools/diff_harness.py --strict` passes with 0 mismatches and throughput parity is validly re-measured, run `bash tools/retire_go.sh --dry-run` and obtain owner sign-off under ADR-010 Criterion 10.
