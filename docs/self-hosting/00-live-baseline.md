# WON Self-Hosting — Live Repository & Governance Baseline (WP0)

> **Established**: 2026-12-07  
> **Repository**: `https://github.com/KitiLab/WON`  
> **Branch / HEAD**: `main` at `545d9684cededd12fb7be103d063ccb882a067fa` (`origin/main` identical, working tree clean)  
> **Latest CI**: Run [`47830910804`](https://github.com/KitiLab/WON/actions/runs/47830910804) (`success`, all 4 jobs green on `545d968`, following `47830478638` on `46b2d76`)

## Native Host Environment Probed
- **OS / Arch**: macOS `26.7.3` (`25G342`), `x86_64`
- **Bootstrap Go**: `go1.27.4 darwin/amd64` (`compiler/poc/`)
- **C Compiler / Triple**: `Apple clang version 21.0.0 (clang-2100.1.1.101)`, `x86_64-apple-darwin25.6.0`
- **SDK**: `/Library/Developer/CommandLineTools/SDKs/MacOSX.sdk`
- **GPG Signing**: Active (`ed25519/A8F20C1C`, `tanhank <tanhank.dev@gmail.com>`)
- **GitHub CLI**: Authenticated (`tanhank`, scopes: `gist, read:org, repo, workflow`)

## Target Matrix
1. `linux-x86_64-gnu` (verified via Ubuntu CI `47830910804` with `WON_REQUIRE_SANITIZERS=1`, GCC + Clang ASan/UBSan)
2. `macos-x86_64` (verified locally + `macos-15-intel` CI `47830910804`)
3. `macos-arm64` (verified via `macos-15` ARM64 CI `47830910804`)

## Governance Baseline
- `ADR-010` (`ACCEPTED`): Stage 0 (`wonc0`, `compiler/poc/`) → Stage 1 (`wonc1`, `compiler/wonc/`) → Stage 2 (`wonc2`) → Stage 3 convergence (`Emit(wonc1, src) == Emit(wonc2, src)`).
- `docs/language-spec/self-hosting-and-bootstrap.md`: Draft 0.1, status `SPECIFIED` (used as prerequisite checklist; governance status preserved as `SPECIFIED`).
- Go retirement requires all 10 ADR-010 criteria plus formal owner sign-off.
