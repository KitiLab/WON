# WON `4.7.A` Release Engineering Report

**Numeric Base Version**: `4.7.0` (`VERSION` preserved for semver CI compatibility)  
**Milestone**: `4.7.A` (KATS NOVA — Native MCP `2026-07-28`, Safe Stdlib Sandbox, Native Stdlib Search & Formal Verification Foundation)

## Summary of Changes

### 1. Native MCP `2026-07-28` Server (`compiler/won/main.won`)
- Implemented `server/discover` and stateless per-request `_meta["io.modelcontextprotocol/protocolVersion"]` handling with `resultType`, `ttlMs`, `cacheScope`, and `structuredContent`.
- Implemented JSON-RPC `-32022` (`Unsupported protocol version`) with `data.supported` and `data.requested`, plus standard `-32700`, `-32600`, `-32601`, `-32602` error responses.
- Preserved full legacy `2024-11-05` and `2025-03-26` compatibility (`initialize`, `notifications/initialized`, `ping`, `shutdown`).
- Preserved string and integer JSON-RPC `id`s, added 2 MiB line cap, unbuffered stdout + `fflush` after every reply, and replaced ad-hoc substring parsing with a structurally aware JSON parser immune to spoofed keys inside `"source"`.

### 2. Safe Pure-Stdlib Capability Boundary (`--allow-caps=stdlib`)
- Added `cap::stdlib` (`128`) in `compiler/wonc/security/cap.won` and pure-module span tracking (`entry_byte_offset`, `user_c_import_count`, `has_non_pure_mod`) in `compiler/wonc/modules/loader.won`.
- Fixed statement-level `nk_unsafe()` source span tracking in `compiler/wonc/parser/parser.won`.
- Hardened `classify_cap_symbol` with 13 previously unmapped `won_rt_*` fs/net/env symbols.
- `won_test_snippet` now defaults to `allow_caps="stdlib"` while maintaining strict default-deny `seccomp-BPF` (`seal_lock_mask = 31`), `RLIMIT_AS=256 MiB`, `RLIMIT_FSIZE=0`, `RLIMIT_NOFILE=64`, `RLIMIT_CPU`, and sanitized `envp`. User `unsafe:`, `#import`, `std::fs`, `std::net`, `std::process`, and `std::env` remain strictly blocked with `WON-CAP-001`.

### 3. Structured MCP Tool Results & Native `won_stdlib_lookup` (`std/runtime/won_rt.h`)
- Added `won_rt_exec_bin_timeout_ex` for separate stdout/stderr pipes, millisecond timing, truncation detection, process-group kill, and exact exit-code preservation (`isError: false` for expected compile/runtime/timeout outcomes).
- Added `won_rt_stdlib_search`: pure C11 recursive `*.won` declaration scanner (zero `grep`, zero shell, zero `README.md` noise) with deterministic exact/prefix/module/substring/multi-token ranking and pagination.
- Enforced mutual exclusivity of `source` vs `path` in `won_check` and `won_seal_audit`.

### 4. Formal Verification Foundation (`docs/architecture/formal-verification/` & `experimental/formal_verify/`)
- Authored the 8-document formal verification architecture specification (`OVERVIEW.md`, `TIR-SEMANTICS.md`, `FUNCTION-CONTRACTS.md`, `PROOF-CHECKER.md`, `KATS-REFINEMENT.md`, `TRUSTED-BASE.md`, `RATTLE-RESEARCH.md`, `ROADMAP.md`).
- Shipped an isolated, stateless, fail-closed `won.proof/v1` proof-certificate checker prototype under `experimental/formal_verify/` with positive and adversarial negative tests.

## Live Verification Summary (Linux `x86_64`)

- **3-Stage Strict C11 Bootstrap Convergence** (`-std=c11 -Werror=implicit-function-declaration`): **PASS** — Stage 1 == Stage 2 == Stage 3 bit-identical (`bootstrap/seed/wonc.won.c` SHA-256 `042735af33558fe3ce07e0d0dba245cbe8ed41ad5f2d142ee7d3e712727255fb`).
- **`tests/test_4_7_a_mcp.py`** (Groups A–H + Security Matrix S1–S12): **26 / 26 PASS**.
- **`experimental/formal_verify/test_checker.py`**: **2 positive + 6 adversarial negative PASS**.
- **Scope Note**: All runtime tests executed live on Linux `x86_64`. OpenCode CLI itself is not installed in the build sandbox; the `2026-07-28` `server/discover` + stateless `_meta` flow was verified via the `test_4_7_a_mcp.py` protocol harness and should be confirmed with `opencode mcp list` on the target machine.
