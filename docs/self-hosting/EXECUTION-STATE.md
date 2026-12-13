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
| **WP4 (`checker` full)** | Bidirectional expr type inference, `WON-NAM-001`, `WON-MUT-001`, `WON-TYP-001..005`, `WON-MAT-*`, `WON-ADT-*`, `WON-ERR-*` | `EXPERIMENTAL` (PARTIAL — 10%) | Top-level + local `WON-NAM-002`, `WON-NAM-003`, `WON-TYP-006`, `WON-SEC-001` wired; expression inference & match/ADT checking not yet ported |
| **WP5 (`cfg`)** | Place-based Ownership CFG (`compiler/poc/internal/cfg`, 4,869 Go LoC) | `NOT IMPLEMENTED` (NOT STARTED) | Logged in [GO-REMOVAL-LEDGER.md](GO-REMOVAL-LEDGER.md) |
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
2. Complete WP4 (`checker`) until all `WON-NAM-*`, `WON-TYP-*`, `WON-MUT-*`, `WON-MAT-*`, `WON-ADT-*`, and `WON-ERR-*` spec tests match `wonc0` in `tools/diff_harness.py`.
3. Port WP5–WP11 in dependency order (`cfg` → `borrow` → `drop` → `tir` → TIR-driven `c11` → `bindgen` → `cache`/`module`/`CLI`).
4. Only after `tools/diff_harness.py --strict` passes with 0 mismatches and throughput parity is validly re-measured, run `bash tools/retire_go.sh --dry-run` and obtain owner sign-off under ADR-010 Criterion 10.
