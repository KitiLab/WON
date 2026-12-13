# ADR-010 Self-Hosting Acceptance Audit

Date: 2026-12-07 (Audited & Corrected: 2026-12-13)
Repository: `KitiLab/WON`
Baseline Governor: [ADR-010](../decisions/ADR-010-compiler-self-hosting-bootstrap-pipeline.md)

> [!WARNING]
> **Audit Correction (2026-12-13):** The earlier 2026-12-07 report marked Criteria 6 and 7 as PASS and declared Go retirement "READY FOR OWNER APPROVAL." Truth-audit verification ([GO-REMOVAL-LEDGER.md](GO-REMOVAL-LEDGER.md)) confirmed that `compiler/wonc` (`~2.9k` LoC WON vs `~38.6k` LoC Go in `compiler/poc`) does **not** yet implement full type checking, ownership CFG, NLL borrow/provenance checking, drop elaboration, TIR lowering/verification, or Clang bindgen. Its checker previously hardcoded `ownership_checked = true` and `drop_elaborated = true` without performing analysis (now fixed to fail closed with `WON-OWN-000` unless `--allow-unverified-ownership` is explicitly passed for bootstrap).
> **Go retirement is NOT ready.** `compiler/poc/` and `.github/workflows/ci.yml` must remain in place until full parity is achieved.

## ADR-010 10-Criterion Acceptance Matrix (Truth-Audited)

| # | Criterion | Status | Empirical Evidence |
| :--- | :--- | :--- | :--- |
| 1 | `wonc0` (`compiler/poc`) compiles `compiler/wonc` into native `wonc1` | `IMPLEMENTED` | `compiler/poc/bin/wonc build --no-cache -o /tmp/wonc1 compiler/wonc/main.won` exited 0 (verified 2026-12-13) |
| 2 | `wonc1` contains zero Go runtime linkage | `IMPLEMENTED` | Native C11 binary links only host libc/system libraries |
| 3 | `wonc1` compiles `compiler/wonc` into native `wonc2` | `EXPERIMENTAL` | Succeeds with `--allow-unverified-ownership`; default strict mode fails closed (`WON-OWN-000`) until ownership/drop passes are ported |
| 4 | `wonc2` compiles `compiler/wonc` into native `wonc3` | `EXPERIMENTAL` | Succeeds with `--allow-unverified-ownership` |
| 5 | `Emit(wonc1) == Emit(wonc2)` bit-for-bit C11 convergence | `IMPLEMENTED` | `cmp -s /tmp/wonc2.won.c /tmp/wonc3.won.c` exited 0 on bootstrap subset (verified 2026-12-13) |
| 6 | Full Go-free verification suite & differential parity with `wonc0` | `NOT IMPLEMENTED` | Smoke tests + ASan pass on tiny subset (`tools/run_selfhosted_tests.py`), but full `tests/language-spec` + `examples/` parity is not met |
| 7 | Compiler throughput parity against `wonc0` | `NOT IMPLEMENTED` | Earlier `387.57x` / `4.92x` figures were measured on non-equivalent pipelines and are invalid; see [COMPILER-PERFORMANCE-PARITY.md](COMPILER-PERFORMANCE-PARITY.md) |
| 8 | Source-based C11 disaster recovery path verified (zero Go, no checked-in binaries) | `EXPERIMENTAL` | C11 seed compiles with `cc -std=c11 -O2 -Istd/runtime`, but seed only covers current `EXPERIMENTAL` subset |
| 9 | Multi-platform CI workflow covering Linux `x86_64`, macOS `ARM64`, macOS `x86_64` | `IMPLEMENTED` | `.github/workflows/self-hosted-ci.yml` present; existing Go CI (`.github/workflows/ci.yml`) preserved |
| 10 | Owner sign-off to retire `compiler/poc/` and remove Go from primary CI | `PLANNED` | Blocked on full semantic, ownership, borrow, drop, TIR, C11, and bindgen parity ([GO-REMOVAL-LEDGER.md](GO-REMOVAL-LEDGER.md)) |

## Honest Verdict

- **Bootstrap Self-Hosting & Convergence (Stages 0–3 on compiler subset):** `IMPLEMENTED` (with explicit `--allow-unverified-ownership` flag).
- **Full Compiler Feature & Safety Parity with `wonc0`:** `NOT IMPLEMENTED`.
- **Go Retirement Gate (ADR-010 Criterion 10):** `PLANNED` — **NOT READY** for owner approval.
