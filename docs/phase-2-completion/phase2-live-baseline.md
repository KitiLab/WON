# WON Phase 2 — Live Repository & Environment Baseline (WP0)

> **Audit Date**: December 7, 2026  
> **Baseline HEAD**: `8397d4e351ecb427c5f4e77843425d7b03b312a3`  
> **Branch**: `main...origin/main` (0 ahead, 0 behind, clean working tree)  
> **Remote URL**: `https://github.com/KitiLab/WON`  
> **Latest Remote CI**: `47820074996` (`Repository Foundation CI`, `success` — `Bootstrap Compiler Tests` 43s + `Documentation Integrity & Governance` 5s)

---

## 1. Repository & Governance State

- **GPG Signing**: Enabled (`commit.gpgsign=true`, EDDSA key `C32C2FEA22F29E33C7A653E5F43E5D6DA8F20C1C`, `tanhank <tanhank.dev@gmail.com>`). All recent commits (`012ddd0`, `b9059c6`, `053554e`, `02ae0df`, `8397d4e`) verified good signatures.
- **License**: Root `LICENSE` (`Apache-2.0`) intact.
- **CI Workflows**: [`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) — single Linux runner (`ubuntu-latest`) running `Documentation Integrity & Governance` and `Bootstrap Compiler Tests` (`WON_REQUIRE_SANITIZERS=1`, GCC + Clang ASan/UBSan). No macOS Intel or macOS ARM64 CI jobs exist yet.

## 2. Local Development Host State

- **OS**: macOS `26.7.3` (Build `25G342`), Darwin Kernel `25.6.0`
- **Host Architecture**: `x86_64` (Intel Hackintosh)
- **Go**: `go1.27.4 darwin/amd64` (`/opt/local/bin/go`)
- **C Compiler**: `Apple clang version 21.0.0 (clang-2100.1.1.101)` (`/usr/bin/clang`); `/usr/bin/gcc` is Apple Clang alias (no GNU GCC installed)
- **SDK / Sysroot**: `/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk` (contains `usr/include/zlib.h` and `usr/include/sqlite3.h`)
- **Backend Selected Target**: Hardcoded `DefaultLinuxX86_64()` (`linux/x86_64` LP64) in [`target.go`](../../compiler/poc/internal/codegen/c11/target.go#L16-L47)

## 3. Local Test Baseline (`go test ./... -count=1`)

- **Result**: `903 passed, 41 failed, 4 skipped` across 19 Go packages (`gofmt -d .` empty, `go vet ./...` pass).
- **41 Failures Breakdown** (all host/target-assumption failures, 0 compiler logic regressions):
  - **16** hardcoded `/usr/include/zlib.h` failures (`bindgen`: 1, `codegen`: 1, `c11`: 1, `tests`: 13).
  - **1** Darwin LP64 C typedef mismatch (`TestCodegenStrictISOC11Compliance`: `uint64_t *` = `unsigned long long *` vs `uLongf *` = `unsigned long *`).
  - **24** missing GNU GCC failures in `c11` (`slice_exec_test.go`, `slice_empty_test.go`, `slice_zero_copy_test.go`, `slice_zst_test.go`).
- **4 Skips**: `TestC11SliceSanitizerGCC`, `TestC11SliceSanitizerSuiteIndependence`, `TestC11SliceParamNativeExecAndSanitizer/gcc`, `TestC11SliceReturnNativeExecAndSanitizer/gcc` (honest skips for missing GNU GCC locally).

## 4. Documentation Discrepancies Identified

1. [`docs/roadmap.md`](../roadmap.md): Header still says `2C.3.0.2`; Phase `2C.4.1–2C.4.3` are implemented and `2C.4.4` is pending closure.
2. [`docs/language-spec/README.md`](../language-spec/README.md): Line 43 says `2B.3 Drop Planned` (actually `IMPLEMENTED` in `2B.3` and native execution in `2C.1–2C.2.2`); line 84 still says `wonc0` supports only Phase 0 vertical slice.
3. [`docs/design/phase-2c.4-slice-function-apis.md`](../design/phase-2c.4-slice-function-apis.md): References `slice_fn_test.go` historically, whereas actual implementation tests are `slice_provenance_test.go`, `slice_param_test.go`, `slice_return_test.go`, and `slice_cli_test.go`.
4. **Module & Collection Boundaries**: [`modules-and-visibility.md`](../language-spec/modules-and-visibility.md) is `SPECIFIED` (not yet implemented); `Vec[T]` / `HashMap[K, V]` remain gated (`WON-GEN-002`) per `ADR-012` / `slice-abi.md`.
