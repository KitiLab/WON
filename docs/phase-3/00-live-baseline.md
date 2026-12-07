# Phase 3 Live Baseline Audit

Date: 2026-12-08
Repository: `KitiLab/WON`
Starting `HEAD` (`main` & `origin/main`): `2d7f318aef467f815c42c6800e8e2db938f12a31`

## Git, Signing & CI Verification

- Working tree: clean.
- GPG signing: enabled, key `C32C2FEA22F29E33C7A653E5F43E5D6DA8F20C1C`, recent commits (`94f1917`..`2d7f318`) verified signed.
- Primary CI (`Repository Foundation CI`, run `47860225296`): `Documentation Integrity & Governance`, `Bootstrap Compiler Tests`, `macOS Native Compiler Tests (macos-15-intel)` passing (`macos-15` queued).
- Self-Hosted CI (`Self-Hosted WON Compiler CI`, run `47860225489`): `ubuntu-latest` (`37s`) and `macos-15-intel` (`1m57s`) passing (`macos-15` queued; `macos-15` verified in `47858823068` in `39s`).

## Existing Assets

- **Self-Hosted Compiler (`compiler/wonc/`)**:
  - `main.won` (CLI: `version`, `check`, `build`)
  - `diagnostics/diag.won`, `lexer/lexer.won`, `ast/ast.won`, `parser/parser.won`, `checker/checker.won`, `tir/tir.won`, `modules/loader.won`, `codegen/c11.won`, `toolchain/driver.won`
  - Stage 3 exact C11 convergence verified (`4208` lines, `212053` bytes, SHA-256 `870f5d072df371ad41a296823f689c37d13ee533fef2b58696b4964bd66035b3`).
- **Standard Library (`std/`)**:
  - `std/runtime/won_rt.h` (C11/POSIX shim)
  - `std/core/memory.won`, `std/strings/utf8.won`, `std/collections/vec.won`, `std/collections/hashmap.won`, `std/io/files.won`, `std/process/process.won`, `std/json/json.won`.
- **Bootstrap (`compiler/poc/`)**:
  - Retained per ADR-010 Criterion 10 until explicit owner sign-off.

## Phase 3 Target Strategy

- Preserve `wonc` self-hosted compiler in WON (`compiler/wonc/`) as core compiler binary (`wonc`).
- Implement unified developer & AI-agent CLI (`won`) wrapping/driving `wonc` + manifest (`won.toml`), project creation (`won new`), test runner (`won test`), formatter (`won fmt`), `won run`, `won add`, `won doctor`, JSON diagnostics (`--format=json`), `won inspect` / `won query`, `won explain`, `won fix`, `won agent-rules`, LSP (`won lsp`), debugger (`won debug`), and profiler (`won profile`).
- Keep `compiler/poc/` intact until owner approves Criterion 10.
