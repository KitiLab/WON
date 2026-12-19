# WON `4.6.Z-nova` — Four-Phase Engineering Report & Security Audit

> **Release Stamp:** `4.6.Z-nova` (`VERSION` preserved at `4.6.0` for SemVer tag & CI compatibility)  
> **Verification Host:** `Linux 6.12.105+ x86_64` (glibc 2.36)

## 1. Phase-by-Phase Execution Status

### Phase 1 (`4.6.D`) — AI-Native & Trust Foundation
- **Completed & Verified:**
  - **Native `won mcp` (`compiler/won/main.won`):** Zero-Python stdio JSON-RPC 2.0 MCP server implementing `initialize`, `notifications/initialized`, `ping`, `tools/list`, `tools/call`, `shutdown`, and JSON-RPC error codes (`-32700`, `-32601`). Implements all 4 tools: `won_stdlib_lookup`, `won_check`, `won_seal_audit`, and `won_test_snippet` (with 5s `timeout` and temp cleanup). Verified end-to-end in `tests/test_4_6_z_swarm_suite.py`.
  - **Zero-Drift AI Specs (`tools/gen_ai_specs.py`):** Deterministically extracts compiler keywords from `compiler/wonc/lexer/lexer.won` and public APIs from all 59 `std/**/*.won` modules to generate `ai/won.gbnf`, `docs/llms.txt`, and `docs/llms-full.txt`, with `--check` drift enforcement in `.github/workflows/ci.yml`.
  - **4-Gate Library Verification (`won lib-verify` / `tools/won_lib_verify.py`):** Evaluates Gate 1 (spec/compile/run), Gate 2 (adversarial parser/compiler fuzzing), Gate 3 (`wonc audit --format=json` + zero-`unsafe` check), and Gate 4 (median check latency & source footprint).
  - **Tree-sitter Grammar & Editor Polish:** Added `editors/tree-sitter-won/` (`grammar.js`, `package.json`, `queries/highlights.scm`, `queries/indents.scm`) and fixed `editors/install-editors.sh` to stop creating non-working raw Zed symlinks.
  - **OS Integration CI (`.github/workflows/ci.yml`):** Added real `ubuntu-latest` (`xdg-mime query filetype` == `text/x-won`) and `macos-15` (`plutil -lint`, `won-file.icns` validation, `lsregister -dump` for `dev.kitilab.won-source`) verification jobs.

### Phase 2 (`4.7.0`) — Soundness, Package Manager, Production Stdlib & Bindgen
- **Completed & Verified:**
  - **4 New Zero-`unsafe` Stdlib Modules (55 -> 59 modules):** `std/text/regex.won` (bounded backtracking with `REGEX_MAX_STEPS = 100000` ReDoS guard), `std/encoding/toml.won`, `std/encoding/yaml.won`, and `std/net/ws.won` (RFC 6455 handshake & frame codec). All 4 compiled and executed natively via `wonc_z`.
  - **`won bindgen` (`tools/won_bindgen.py` + `won bindgen` CLI):** Deterministic C header -> WON FFI generator with SHA-256 header fingerprint and explicit warnings for unsupported variadic functions and C unions.
  - **`won pkg` (`compiler/won/main.won`):** Unified package management interface (`init`, `list`, `update`, `verify`, `audit`, `publish`) wired to `won.toml` / `won.lock`.
  - **Adversarial Safety Tests (`tests/test_4_6_z_swarm_suite.py`):** Verified `--allow-caps=none` rejects `std::fs::fs` capability usage at compile time and type mismatches are rejected cleanly.
- **Partially Implemented / Ongoing:**
  - `compiler/wonc/borrow/borrow.won` and `compiler/wonc/drop/drop.won` implement local move/borrow state tracking and drop elaboration; full interprocedural lifetime analysis, complete trait coherence, HTTP/2 multiplexing, TLS handshakes, and Zstandard remain incremental follow-up engineering work.

### Phase 3 (`4.8.0`) — Pure Native KATS NOVA & Systems Tooling
- **Completed & Verified:**
  - **KATS NOVA Native Self-Hosting Convergence:** Verified `wonc_kats` -> Stage 2 -> Stage 3 compiling `compiler/wonc/main.won` natively on Linux x86_64 with bit-identical ELF64 output (`SHA-256: b47c3671bbb62cf0c7aa5c935d31ad1060d2a4d3f92622660e1344060166e75b`). `--backend-c` is preserved as a comparison oracle per project policy.
  - **DWARF Debug Info (`--debug`):** Verified real ELF debug sections (`.debug_aranges`, `.debug_info`, `.debug_abbrev`, `.debug_line`, `.debug_str`, `.debug_line_str`, `.debug_rnglists`, `.symtab`) emitted on `examples/tools/wonwc.won`.
  - **4-Target Native Cross-Assembly:** Verified `--target` assembly emission for `linux-x86_64-gnu` (43 KB), `linux-arm64-gnu` (54 KB), `macos-x86_64` (43 KB), and `macos-arm64` (54 KB).
- **Environment-Limited / Remaining:**
  - Native linking of macOS Mach-O binaries from Linux requires Apple SDK sysroots (not redistributable); cross-target execution is verified via GitHub Actions native `macos-15`, `macos-15-intel`, and `ubuntu-24.04-arm` runners.

### Phase 4 (`5.0.0` / `4.6.Z`) — Real-World Benchmarks, Flagship Apps & Security Audit
- **Completed & Verified:**
  - **Flagship App 1 — `wonsandbox` (`examples/apps/wonsandbox/main.won`):** Hardware-sealed AI agent sandbox runner reading TOML capability manifests, testing `SecretVault`, applying `seal::lockdown_compute_only()` / `seal::lockdown_cli_tool()`, and emitting structured JSON security reports (`vault_ok=true`, `locked_down=true`).
  - **Flagship App 2 — `wonlogd` (`examples/apps/wonlogd/main.won`):** 100% zero-`unsafe` native structured log ingestion, level/regex filtering, and JSON summary engine.
  - **Fair Real-World Benchmark (`benchmarks/v4_6_z_realworld/run_realworld_bench.py`):** 50,000,000-byte FNV-1a streaming hash (bit-exact checksum `5161970922139477157` across all 3 compilers, Linux 6.12 x86_64):
    - **WON `4.6.Z-nova` KATS:** `9.875 ms` compile | `66.21 ms` run | `10,024 B` binary
    - **GCC `-O3` (C11):** `37.217 ms` compile | `67.469 ms` run | `15,960 B` binary
    - **Rust (`rustc -O`):** `66.339 ms` compile | `68.321 ms` run | `4,492,552 B` binary
- **Environment-Limited / Remaining:**
  - Physical GPU kernel dispatch (CUDA/Metal/Vulkan) cannot execute inside a CPU-only Linux sandbox; `std/gpu/gpu.won` remains CPU-fallback on non-GPU hosts.

## 2. Independent Adversarial Security Audit Findings
1. **MCP Snippet Execution Isolation (Medium — Documented Constraint):** `won_test_snippet` enforces a 5-second `timeout` and removes temporary files, but executes with the invoking user's OS privileges. Multi-tenant or untrusted MCP deployments should compile snippets with `--seal-caps=none` or run `won mcp` inside a container/namespace.
2. **Regex Engine ReDoS Bound (Mitigated):** `std/text/regex.won` enforces `REGEX_MAX_STEPS = 100000` and contains zero `unsafe:` blocks, preventing catastrophic backtracking hangs.
3. **Path Traversal Guard (Verified):** `won mcp` validates `path` inputs via `has_path_traversal()` before reading user-supplied files.
4. **Hardware vs. Kernel vs. Software Security Distinction:** Intel MPK/PKU (`vault_hw_pku`) is hardware-enforced only on CPUs exposing PKU; on non-PKU CPUs, `SecretVault` falls back to OS-enforced `PROT_NONE` + `mlock` + `MADV_DONTDUMP`. `mseal`, Landlock, and seccomp are Linux kernel-enforced; `--allow-caps` is compile-time static enforcement.
