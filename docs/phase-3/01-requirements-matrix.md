# Phase 3 Requirements & Gap Matrix

Status Classification: `IMPLEMENTED AND VERIFIED`, `PARTIALLY IMPLEMENTED`, `IMPLEMENTED BUT UNVERIFIED`, `MISSING`, `DEFERRED`, `REQUIRES OWNER APPROVAL`.

| Area | Requirement | Initial Status | Phase 3 Action |
| :--- | :--- | :--- | :--- |
| Self-Hosted Compiler | `wonc` Stage 1-3 convergence (`check`, `build`, `version`) | `IMPLEMENTED AND VERIFIED` | Keep WON-native; extend flags (`--emit-c`, `--format=json`, `--debug`, `--release`) |
| Unified CLI (`won`) | `new`, `build`, `run`, `check`, `test`, `fmt`, `add`, `inspect`, `query`, `explain`, `fix`, `doctor`, `version` | `MISSING` | WP1: Implement unified CLI + `won.toml` manifest + templates |
| Formatter (`won fmt`) | Idempotent 4-space canonical WON formatter | `MISSING` | WP1: Implement & verify idempotence across fixtures |
| Generics & Traits | Generic functions/structs; trait decl/impl & coherence solver | `PARTIALLY IMPLEMENTED` (structs exist in `wonc0`; traits missing) | WP2: Design doc + trait/generic checker & C11 lowering in `wonc` |
| Conditional Copy & Drop | Generic Copy propagation; user `impl Drop` | `PARTIALLY IMPLEMENTED` (`Drop` missing) | WP2: Implement conditional Copy rules; publish `impl Drop` owner-approval proposal |
| Error Conversion | `From`/`Into` with `?` (`WON-ERR-002`) | `MISSING` | WP2: Specify & implement approved subset |
| Structured Concurrency | `scope`/task lifecycle, `Send`/`Sync`, native work-stealing/OS scheduler | `MISSING` | WP3: Consolidated concurrency design + owner-approval gate for unresolved APIs; `Send`/`Sync` static rules + pthread/kqueue/epoll prototype |
| Stdlib Maturity | `std/` (`core`, `strings`, `collections`, `io`, `process`, `json`, networking, `test`) | `PARTIALLY IMPLEMENTED` | WP4: Audit & expand `std/` (buffers, paths, env, testing assertions, TCP/socket foundations) |
| Benchmarks & Perf | ADR-005 harness (5 warmups, 30 runs, median/IQR/p99, JSON raw) + safe O2/pass audit | `PARTIALLY IMPLEMENTED` | WP5/WP12: ADR-005 benchmark runner, compiler/runtime baselines, safe optimizations |
| AI Query & JSON | `--format=json`, `inspect`, `query`, JSON-RPC 2.0 offline stdio protocol | `MISSING` | WP6: Implement versioned JSON schemas + `won inspect`/`won query`/`won rpc` |
| Diagnostics / Explain / Fix | `won explain <code>`, `won fix --dry-run/--apply/--format=json` | `MISSING` | WP7: Implement diagnostic registry, explain DB, safe span-based patches |
| AI Guide & `AGENTS.md` | Versioned AI guide, `won agent-rules --check/--json`, compact context, agent loop | `MISSING` | WP8: Generate from compiler metadata; run 2-environment agent verification loop |
| LSP Foundation | `won lsp` stdio JSON-RPC (init, sync, diagnostics, hover, goto-def, symbols, fmt) | `MISSING` | WP9: Implement semantic LSP server foundation |
| Debug & Profile | `won debug` (DWARF `-g`, lldb/gdb adapter), `won profile` (CPU sampling / timing) | `MISSING` | WP10: Implement DWARF line mapping / debugger & profiler wrappers |
| Applications | Realistic multi-module CLI, JSON, FFI, concurrent, HTTP apps | `MISSING` | WP11: Build & test verified sample apps under `examples/` |
| Multi-Platform CI | Linux x86_64, macOS Intel, macOS ARM64 | `IMPLEMENTED AND VERIFIED` | WP14: Expand CI to test `won` CLI, JSON, LSP, benchmarks on all 3 targets |
| Go Retirement | Remove `compiler/poc/` and Go CI | `REQUIRES OWNER APPROVAL` | Retain `compiler/poc/` and `ci.yml` until owner approves Criterion 10 |
