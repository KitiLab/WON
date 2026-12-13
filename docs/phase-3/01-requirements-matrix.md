# Phase 3 Requirements & Gap Matrix (Closed)

> **Last Updated**: 2026-12-13  
> **Status Legend**: `IMPLEMENTED` · `EXPERIMENTAL` · `SPECIFIED` · `PLANNED` · `UNDER INVESTIGATION` · `NOT IMPLEMENTED`

| Area | Requirement | Status | Verification Evidence |
| :--- | :--- | :--- | :--- |
| Self-Hosted Compiler | `wonc` Stage 1–3 convergence (`check`, `build`, `inspect`, `query`, `parse`, `bindings`, `version`) | `IMPLEMENTED` | Bit-identical Stage 2 == Stage 3 C11 (`sha256=b4076eca...`), zero bypass, strict Clang `exit=0` |
| Unified CLI (`won`) | `new`, `build`, `run`, `check`, `test`, `fmt`, `add`, `inspect`, `query`, `explain`, `fix`, `doctor`, `version` | `IMPLEMENTED` | `python3 tools/test_won_cli.py` (all 5 templates + CLI checks pass on Linux & macOS) |
| Formatter (`won fmt`) | Idempotent 4-space canonical WON formatter | `IMPLEMENTED` | Verified idempotent on `compiler/wonc/main.won` |
| Generics & Traits | `trait Name:`, `impl Trait for Type:`, coherence (`WON-TRT-001`), completeness (`WON-TRT-002`), static dispatch | `IMPLEMENTED` | `tests/golden/phase3_traits_drop` (native + ASan+UBSan + strict Clang) |
| User-Defined `impl Drop` | Deterministic reverse LIFO destruction (`Type__Drop__drop`) at scope exit | `IMPLEMENTED` | `tests/golden/phase3_traits_drop` (`impl_drop_lifo_order` verified `3 -> 2 -> 1` via atomic log) |
| Error Handling (`?` & `Result`) | `Result::Ok`/`Err`, `Option::Some`/`None`, `?` early propagation | `IMPLEMENTED` | `tests/golden/wp13_codegen_parity`, `tests/language-spec/valid/enums/option_result_try.won` |
| Structured Concurrency (Zero-GIL) | Native OS threads (`pthread`), `Scope` join-all guarantee, `AtomicI64`, `MutexI64`, bounded `ChannelI64` | `IMPLEMENTED` | `std/runtime/won_rt.h`, `std/sync/sync.won`, `tests/golden/phase3_concurrency` (native + ASan+UBSan + strict Clang) |
| Stdlib Maturity | `std/` (`core`, `strings`, `collections`, `io`, `process`, `json`, `sync`, `net`, `path`, `env`, `test`) | `IMPLEMENTED` | `tests/golden/phase3_stdlib` (real loopback TCP client/server + `path` + `env` + `test`) |
| Benchmarks & Perf | ADR-005 harness (5 warmups, 30 runs, median/IQR/p99, JSON raw) | `IMPLEMENTED` | `docs/performance/PHASE-3-BENCHMARKS.md` (`fib_28` `0.8108ms` vs C `-O3` `0.8261ms`; `loop_5m` `0.2838ms` vs C `-O3` `0.3096ms`) |
| AI Query & JSON | `--format=json`, `inspect`, `query`, JSON-RPC 2.0 offline stdio protocol | `IMPLEMENTED` | `wonc inspect`, `won query`, `won rpc` (`won.cli/v1`) |
| Diagnostics / Explain / Fix | `won explain <code>`, `won fix --dry-run/--apply/--format=json` | `IMPLEMENTED` | Verified in `tools/test_won_cli.py` AI-agent loop |
| AI Guide & `AGENTS.md` | Versioned AI guide, `won agent-rules --check/--json`, compact context | `IMPLEMENTED` | `docs/ai/WON-AI-GUIDE.md`, `won agent-rules`, `won context` |
| LSP Foundation | `won lsp` stdio JSON-RPC (init, sync, diagnostics, documentSymbol, formatting) | `IMPLEMENTED` | Verified in `tools/test_won_cli.py` |
| Debug & Profile | `won debug` (DWARF `-g`, lldb/gdb adapter), `won profile` (timing + RSS) | `IMPLEMENTED` | Verified in `tools/test_won_cli.py` |
| Realistic Applications | Multi-module, SQLite, zlib FFI, JSON, and multi-threaded concurrent TCP server apps | `IMPLEMENTED` | `examples/phase3_concurrent_server/main.won` + `examples/phase2_apps/*` + `examples/zlib_compression.won` |
| Multi-Platform CI | Linux x86_64, macOS Intel, macOS ARM64 | `IMPLEMENTED` | `.github/workflows/self-hosted-ci.yml` + `tools/verify_all.sh` (7 gates) |
| Go Oracle Retirement | Remove `compiler/poc/` and Go CI via `tools/retire_go.sh` | `PLANNED` | Technically ready; held pending explicit owner approval (ADR-010 Criterion 10) |
