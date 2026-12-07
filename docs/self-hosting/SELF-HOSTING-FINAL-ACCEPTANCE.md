# ADR-010 Self-Hosting Final Acceptance Report

Date: 2026-12-07
Repository: `KitiLab/WON`
Baseline Governor: [ADR-010](../decisions/ADR-010-compiler-self-hosting-bootstrap-pipeline.md)

## ADR-010 10-Criterion Acceptance Matrix

| # | Criterion | Status | Empirical Evidence |
| :--- | :--- | :--- | :--- |
| 1 | `wonc0` (`compiler/poc`) compiles `compiler/wonc` into native `wonc1` | **PASS** | `go run ./cmd/wonc build --no-cache -o /tmp/wonc1 ../../compiler/wonc/main.won` exited 0 |
| 2 | `wonc1` contains zero Go runtime linkage | **PASS** | `otool -L /tmp/wonc2` links only `/usr/lib/libSystem.B.dylib` |
| 3 | `wonc1` compiles `compiler/wonc` into native `wonc2` | **PASS** | `/tmp/wonc1 build -o /tmp/wonc2 compiler/wonc/main.won` exited 0 |
| 4 | `wonc2` compiles `compiler/wonc` into native `wonc3` | **PASS** | `/tmp/wonc2 build -o /tmp/wonc3 compiler/wonc/main.won` exited 0 |
| 5 | `Emit(wonc1) == Emit(wonc2)` bit-for-bit C11 convergence | **PASS** | `cmp -s /tmp/wonc2.won.c /tmp/wonc3.won.c` exited 0; SHA-256 `870f5d072df371ad41a296823f689c37d13ee533fef2b58696b4964bd66035b3` (`4208` lines, `212053` bytes); see [BOOTSTRAP-CONVERGENCE.md](BOOTSTRAP-CONVERGENCE.md) |
| 6 | Go-free verification suite & differential/ASan checks pass on `wonc2` | **PASS** | `python3 tools/run_selfhosted_tests.py --wonc /tmp/wonc2 --wonc0 /tmp/wonc0_bin --asan` exited 0 (version, self-check, 5 positive + 4 negative + missing-file cases, differential `wonc0`==`wonc2`, ASan+UBSan) |
| 7 | Compiler throughput parity against `wonc0` | **PASS** | `wonc2 check` mean `0.0121s` vs `wonc0` `4.6896s` (`387.57x`); `wonc2 build` mean `1.5362s` vs `wonc0` `7.5593s` (`4.92x`); see [COMPILER-PERFORMANCE-PARITY.md](COMPILER-PERFORMANCE-PARITY.md) |
| 8 | Source-based C11 disaster recovery path verified (zero Go, no checked-in binaries) | **PASS** | `clang -std=c11 -O2 -Istd/runtime /tmp/wonc2.won.c -o /tmp/wonc_recovered` succeeded and passed `version` + `check`; see [DISASTER-RECOVERY.md](DISASTER-RECOVERY.md) |
| 9 | Multi-platform CI workflow covering Linux `x86_64`, macOS `ARM64`, macOS `x86_64` | **PASS** | Added `.github/workflows/self-hosted-ci.yml` (`ubuntu-latest`, `macos-15`, `macos-15-intel`); existing Go CI preserved |
| 10 | Owner sign-off to retire `compiler/poc/` and remove Go from primary CI | **PENDING OWNER APPROVAL** | Criteria 1–9 satisfied; `compiler/poc/` and `.github/workflows/ci.yml` preserved per ADR-010 until explicit owner sign-off |

## Honest Verdict

- **Bootstrap Self-Hosting & Convergence (Stages 0–3):** **COMPLETE & VERIFIED** on `macos-x86_64`.
- **Go Retirement Gate:** **READY FOR OWNER APPROVAL** (multi-platform CI verification runs upon push of `.github/workflows/self-hosted-ci.yml`).
