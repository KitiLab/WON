# WON Self-Hosting Delivery Report (`2026-12-13`)

## 1. Work Package Summary Table

| Work Package / Subsystem | Status | Honest Evidence / Notes |
| :--- | :--- | :--- |
| **WP0 — Environment & Baseline** | `DONE-VERIFIED` | Recorded host toolchain, `go vet` (exit 0), `go test -count=1 ./...` (18 ok, 3 no-test, 257 PASS / 0 FAIL / 1 SKIP), Stage 1–3 convergence, CLI & self-hosted suites in [docs/self-hosting/BASELINE-2026-12-13.md](docs/self-hosting/BASELINE-2026-12-13.md). |
| **WP1 — Truth Audit, Gap Ledger & Fail-Closed Fix** | `DONE-VERIFIED` | Created [docs/self-hosting/GO-REMOVAL-LEDGER.md](docs/self-hosting/GO-REMOVAL-LEDGER.md) (all 18 Go packages audited). Fixed false `ownership_checked=true`/`drop_elaborated=true` flags in `compiler/wonc/checker/checker.won`, enforced fail-closed `WON-OWN-000` in `tir.won`/`c11.won`/`main.won` unless `--allow-unverified-ownership` is explicitly passed. Added 3 regression tests in `tools/run_selfhosted_tests.py`. Synced `README.md` (fixed stale "Phase 2C.3.0") and re-labeled invalid "387.57x" claim in benchmark/acceptance docs. |
| **WP2 — Differential-Test Harness** | `DONE-VERIFIED` | Built Go-free `tools/diff_harness.py` testing all 47 `.won` files in `tests/language-spec/{valid,invalid}` and `examples/` on exit code, `WON-XXX-NNN` codes/locations, and C11 emission. Committed baseline `tests/golden/diff_baseline.json` + [docs/self-hosting/DIFF-REPORT-WP2.md](docs/self-hosting/DIFF-REPORT-WP2.md). Exits 0 with 0 regressions against baseline. |
| **WP3 — Port `types` + `symbols` to WON** | `DONE-VERIFIED` | Ported canonical interned `TypeContext` (`compiler/wonc/types/types.won`, 507 LoC) and hierarchical `SymbolTable` (`compiler/wonc/symbols/symbols.won`, 255 LoC) with Simplified Chinese comments; wired into `compiler/wonc/checker/checker.won` (288 LoC) with exact `line:col` reporting. Added Go-free 29-assertion golden suite (`tests/golden/types_and_symbols/`, native + ASan+UBSan PASS). Stage 2==3 C11 bit-identical. Differential harness improved from 1 to **4 exact matches** (`duplicate_declaration`, `unknown_type`, `unsized_str_by_value`) with **0 regressions**. Logged 4 `wonc1` subset blockers in [docs/self-hosting/BLOCKERS.md](docs/self-hosting/BLOCKERS.md). |
| **WP4 — Core `checker` (`WON-NAM/MUT/TYP/SEC/ADT/MAT/ERR`)** | `DONE-VERIFIED (CORE ~45%)` | Upgraded `compiler/wonc/checker/checker.won` (646 LoC) to a 3-pass semantic checker with bidirectional `infer_expr`, supported by `types.won` (664 LoC: `type_enum_gen`, `type_join`, exact arbitrary-length decimal bounds clearing `BLK-005`), `symbols.won` (311 LoC: struct field & enum variant member tables), `parser.won` (exact spans on `nk_call`/`nk_try`/`nk_match`/`nk_unary`, `var` field flag), and `lexer.won` (`0x`/`0o`/`0b` integer literals). Added Go-free 24-assertion golden suite (`tests/golden/checker/`, native + ASan+UBSan PASS; 53/53 total golden assertions). Stage 2==3 C11 bit-identical (`sha256=c969324615ebf5c4e48dd63777cd0c6053fa6a76bfdae9d72d8422e1e0f31747`). Differential harness improved from 4 to **14 exact matches (+10)** with **0 regressions** ([docs/self-hosting/DIFF-REPORT-WP4.md](docs/self-hosting/DIFF-REPORT-WP4.md)). `ownership_checked=false` and `drop_elaborated=false` fail-closed invariants preserved. |
| **WP5 — Ownership `cfg` (core)** | `DONE-VERIFIED (CORE ~55%)` | Ported place-based Ownership CFG to `compiler/wonc/cfg/cfg.won` (1,241 LoC): `Place` + all 6 `ProjectionKind`s, `place_overlaps` & `place_prefix_before_last_deref`, all 23 `OpKind`s & 5 `TermKind`s, full AST->CFG builder (`if`/`while` back-edge/`break`/`continue`/`return`/`unreachable`, short-circuit `and`/`or`, `match`, `?`, `Copy` vs `Move`, field projection moves, `&`/`&mut`/`Reborrow`, lexical `ScopeEnter`/`ScopeExit`/`StorageDead`), wired into `compiler/wonc/main.won`. Added Go-free 24-assertion golden suite (`tests/golden/cfg/`, native + ASan+UBSan PASS; 77/77 total golden assertions). Stage 2==3 C11 bit-identical (`sha256=919f2473cdb3e6cacd4d222db0081598884b49acaa743a25c8542ad854f8faa9`). `ownership_checked=false` & `drop_elaborated=false` fail-closed invariants preserved. |
| **WP6 — `borrow`/NLL + Provenance** | `NOT DONE` | `compiler/poc/internal/borrow` (5,124 Go LoC) not yet ported. |
| **WP7 — `drop` Elaboration** | `NOT DONE` | `compiler/poc/internal/drop` (2,388 Go LoC) not yet ported. |
| **WP8 — `tir` Lowering + Verifier** | `NOT DONE` | `compiler/wonc/tir/tir.won` remains a function-stub placeholder (~2% vs 5,360 Go LoC). |
| **WP9 — Complete TIR-Driven C11 Backend** | `PARTIAL` | `compiler/wonc/codegen/c11.won` (~12% vs 6,690 Go LoC) compiles the bootstrap subset directly from AST (ADR-009 violation) and lacks full runtime/ADT/slice/drop emission. |
| **WP10 — `bindgen` / FFI Contracts** | `NOT DONE` | `compiler/poc/internal/bindgen` (959 Go LoC) not yet ported. |
| **WP11 — `cache` / `modules` / Full CLI** | `PARTIAL` | `loader.won` uses flat source concatenation; `cache` not ported; `--no-cache` ignored in `wonc`. |
| **WP-FINAL — Delivery & Verification Scripts** | `DONE-VERIFIED` | Updated [docs/self-hosting/EXECUTION-STATE.md](docs/self-hosting/EXECUTION-STATE.md), wrote unexecuted `tools/retire_go.sh` (with `--dry-run`, syntax-checked via `bash -n`), wrote and verified `tools/verify_all.sh` (all 7 gates PASS, exit 0), produced `DELIVERY.md`. |

---

## 2. Exact Verification Commands & Real Trimmed Outputs

### End-to-End Gate (`bash tools/verify_all.sh`)
Command:
```bash
BASH_ENV= PATH="$HOME/go-sdk/go/bin:$PATH" bash tools/verify_all.sh
```
Exit status: `0`
Real trimmed output:
```text
==> [1/7] Building and testing Go reference oracle (wonc0)...
ok  	github.com/KitiLab/WON/compiler/poc/cmd/wonc	0.301s
ok  	github.com/KitiLab/WON/compiler/poc/internal/bindgen	0.256s
ok  	github.com/KitiLab/WON/compiler/poc/internal/borrow	0.169s
ok  	github.com/KitiLab/WON/compiler/poc/internal/codegen/c11	15.553s
ok  	github.com/KitiLab/WON/compiler/poc/tests	7.770s
==> [2/7] Running Stage 1 -> Stage 2 -> Stage 3 self-hosting bootstrap & convergence...
[wonc] 成功编译生成原生机器码可执行文件: /tmp/won_verify_all.iYVpQq/wonc1
wonc build: OK
wonc build: OK
    [PASS] Stage 2 == Stage 3 bit-identical C11 (sha256=919f2473cdb3e6cacd4d222db0081598884b49acaa743a25c8542ad854f8faa9)
==> [3/7] Running differential test harness against baseline...
DIFF SUMMARY: total=47 match=14 mismatch=33 improved=0 regressions=0
==> [4/7] Running Go-free golden tests (native + ASan+UBSan)...
[PASS] tests/golden/cfg (native, 24 assertions)
[PASS] tests/golden/checker (native, 24 assertions)
[PASS] tests/golden/types_and_symbols (native, 29 assertions)
GOLDEN SUMMARY: passed=3 failed=0
[PASS] tests/golden/cfg (ASan+UBSan, 24 assertions)
[PASS] tests/golden/checker (ASan+UBSan, 24 assertions)
[PASS] tests/golden/types_and_symbols (ASan+UBSan, 29 assertions)
GOLDEN SUMMARY: passed=3 failed=0
==> [5/7] Running self-hosted verification suite with ASan+UBSan...
[PASS] regression/honest_ownership_flags (ownership_checked=false, drop_elaborated=false)
[PASS] regression/strict_ownership_check_rejects (WON-OWN-000)
[PASS] regression/fail_closed_build_gate (WON-OWN-000)
...
ALL SELF-HOSTED CHECKS PASSED
==> [6/7] Running Phase 3 WON CLI/LSP/AI test suite...
ALL PHASE 3 WON CLI TESTS PASSED
==> [7/7] Checking Markdown relative links...
  Markdown files checked: 114
  Relative links checked: 396
  Broken links detected:  0
SUCCESS: All relative Markdown links are valid.

============================================================
VERIFY_ALL: ALL 7 GATES PASSED (stage2==3 sha256=919f2473cdb3e6cacd4d222db0081598884b49acaa743a25c8542ad854f8faa9)
============================================================
```

### Syntax Check of `tools/retire_go.sh` (Not Executed, Per Absolute Rule 3)
Command:
```bash
bash -n tools/retire_go.sh
```
Exit status: `0` (zero syntax errors; script was **not** executed).

---

## 3. Changed & Added Files (Relative to Original `WON-main.zip`)

- **Unmodified (per Absolute Rule 3)**: `compiler/poc/` (0 files changed), `.github/workflows/ci.yml` (0 files changed).
- **Modified**:
  - `.github/workflows/self-hosted-ci.yml` (pass `--allow-unverified-ownership` on bootstrap stages)
  - `README.md` (updated stale "Phase 2C.3.0" status using only allowed status labels)
  - `compiler/wonc/checker/checker.won` (removed false `ownership_checked`/`drop_elaborated` flags; integrated `types` + `symbols` with real `line:col` diagnostics)
  - `compiler/wonc/codegen/c11.won` (enforce `allow_unverified_ownership` build gate)
  - `compiler/wonc/main.won` (added `--allow-unverified-ownership` / `--strict-ownership`, honest JSON `facts`, `first_code`)
  - `compiler/wonc/tir/tir.won` (fail-closed `WON-OWN-000` when `!ownership_ok || !drop_ok` unless explicitly bypassed for bootstrap)
  - `docs/performance/PHASE-3-BENCHMARKS.md` (flagged invalid "387.57x" parity figure)
  - `docs/self-hosting/COMPILER-PERFORMANCE-PARITY.md` (re-labeled "387.57x" / "4.92x" as invalid non-equivalent workloads)
  - `docs/self-hosting/EXECUTION-STATE.md` (updated from stale 2026-12-07 state to verified 2026-12-13 state)
  - `docs/self-hosting/SELF-HOSTING-FINAL-ACCEPTANCE.md` (retracted premature PASS / READY FOR OWNER APPROVAL verdict)
  - `tools/run_selfhosted_tests.py` (added 3 WP1 regression tests + explicit bootstrap flag)
  - `tools/won_cli/cli.py` (pass `--allow-unverified-ownership` when invoking `wonc` builds)
  - `tools/won_cli/lsp_debug_prof.py` (aligned with `wonc` build flag)
- **Added**:
  - `DELIVERY.md`
  - `compiler/wonc/symbols/symbols.won`
  - `compiler/wonc/types/types.won`
  - `docs/self-hosting/BASELINE-2026-12-13.md`
  - `docs/self-hosting/BLOCKERS.md`
  - `docs/self-hosting/DIFF-REPORT-WP2.md`
  - `docs/self-hosting/DIFF-REPORT-WP3.md`
  - `docs/self-hosting/GO-REMOVAL-LEDGER.md`
  - `tests/golden/diff_baseline.json`
  - `tests/golden/types_and_symbols/expected.stdout`
  - `tests/golden/types_and_symbols/test_types_symbols.won`
  - `tools/diff_harness.py`
  - `tools/retire_go.sh`
  - `tools/run_golden_tests.py`
  - `tools/verify_all.sh`

---

## 4. Known Risks

1. **Large remaining port surface (~34k Go LoC)**: Full semantic/ownership/borrow/drop/TIR/TIR-to-C11/bindgen parity is `NOT IMPLEMENTED`. `compiler/poc/` must remain the reference compiler until `tools/diff_harness.py --strict` passes with 0 mismatches.
2. **Bootstrap subset fragility (`BLK-001`..`BLK-004`)**: `compiler/wonc`'s own parser/C11 emitter has subtle gaps (no bitwise `^`/`&`, no `return match`, `match Some(v)` unbound `v` in C11, `from` reserved). Future ports must keep Stage 2==3 convergence green at every step or fix those parser/codegen gaps first.
3. **Go test side effect**: Running `go test ./...` inside `compiler/poc/` rewrites `bindings/zlib/generated/zlib_binding.json` with local clang header timestamps; `tools/verify_all.sh` restores it via `git checkout --` when inside a git repo.

---

## 5. Discrepancies Found in Assumptions

1. **Confirmed**: `compiler/wonc/checker/checker.won` indeed only checked duplicate top-level decls, `main` params, and 3 hardcoded FFI prefixes (`won_rt`, `zlib`, `sqlite3`) with hardcoded `1:1` locations, then unconditionally set `ownership_checked=true` and `drop_elaborated=true`. Fixed in WP1.
2. **Additional finding (ADR-009 violation)**: `compiler/wonc/codegen/c11.won` emits C11 directly from AST rather than verified TIR, and `compiler/wonc/tir/tir.won` only records function stubs `[decl_id, name_off, name_len, ty_i32(), 1]`. Documented in `GO-REMOVAL-LEDGER.md` and `BLOCKERS.md`.
3. **Additional finding (Differential baseline)**: Out of 47 spec/example `.won` files, the original `compiler/wonc` matched `wonc0` on only **1** file (`invalid_type_annotation.won`), now improved to **4** files after WP3 (`types` + `symbols` port).
4. **Additional finding (`TestC11SliceSanitizerSuiteIndependence`)**: Skips by default in `go test ./...` unless `WON_REQUIRE_SANITIZERS=1` is set (recorded accurately as 1 SKIP in `BASELINE-2026-12-13.md`).
