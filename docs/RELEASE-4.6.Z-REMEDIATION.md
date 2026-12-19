# WON 4.6.Z Security, Soundness & Performance Remediation Release

**Release Overlay:** `WON-4.6.Z-full-remediation-release.zip`  
**Base Version:** `VERSION` `4.6.0` (unchanged) | Toolchain: `4.6.Z-nova`  
**Stage 1 == Stage 2 == Stage 3 Converged ELF64 SHA-256:** `05088f5130bfe6eef20c6ebe48ff1e27ba5e36ccc1b10c4e1e5ca01eaa307220`  
**Native `won` CLI ELF64 SHA-256:** `aae70a7b11ffc92bc5529c1ea6bac96f6c6379cb7e8552d3c2cb17ad0d8f1ce4`

## 1. Highlights

- **Memory & Type Soundness (`CRIT-01`, `HIGH-01`, `MED-01`, `MED-03`):**
  - Borrow checker now blocks inner-block reference escapes into outer-scope variables (`WON-MEM-003`).
  - Parser terminates cleanly on deeply nested `if` blocks (`WON-SYN-010`) with zero infinite loops.
  - Typechecker rejects recursive payload enums and mutual struct-enum value cycles (`WON-TYP-005`).
  - C11 and KATS NOVA backends now match deterministically on shifts `>= width`, `/ 0`, and `INT64_MIN / -1`.
- **Runtime & MCP Security (`CRIT-02`, `HIGH-02`, `HIGH-03`, `HIGH-04`, `MED-02`, `MED-06`):**
  - `won mcp` compiles and runs `won_test_snippet` under `--allow-caps=none --seal-caps` with a portable POSIX `fork`/`execv`/`clock_gettime` 5-second timeout reaper.
  - `won_stdlib_lookup` neutralizes grep option injection (`-rn -F -m 25 --`).
  - All MCP temporary files use private `0700` per-request directories via `won_rt_mkdtemp_0700` with automatic cleanup.
  - `won_check` and `won_seal_audit` reject absolute paths and `..` traversal.
  - Seccomp-BPF filter blocks x32 ABI syscalls (`0x40000000`), `clone3`, `memfd_create`, `unlinkat`, `sendto`, `process_vm_readv/writev`, `userfaultfd`, `bpf`, and `pkey_mprotect`, and enforces `PR_SET_DUMPABLE` checks.
  - `SecretVault` uses dynamic `sysconf(_SC_PAGESIZE)`, fails closed on `mprotect` errors, and executes per-thread PKU transitions unconditionally.
- **Stdlib, Specs & Tooling (`HIGH-05`, `MED-04`, `MED-05`, `LOW-01`, `LOW-02`):**
  - `std/net/ws.won` validates Base64 accept keys to prevent CRLF header injection.
  - `std/encoding/toml.won`, `std/encoding/yaml.won`, and `std/text/regex.won` hardened for escaped quotes, inline comments, indentation, unclosed `[` classes, and >100 KB inputs (**6.01x faster** on 80 KB search via first-byte prefilter).
  - `ai/won.gbnf`, `docs/llms.txt`, and `docs/llms-full.txt` updated to match real `wonc` grammar (29 keywords, 59 std modules, 509 public functions).
  - `tools/won_bindgen.py` emits `file:line` warnings for all skipped C constructs.
  - Hardened JSON-RPC `-32700` error handling, `won pkg list` corrupt manifest validation, `wonsandbox` CLI flag checks, `std/net/http.won`, `editors/install-editors.sh`, and `editors/tree-sitter-won/grammar.js`.

## 2. Detailed Reports

- Security & Soundness Matrix: [`docs/REMEDIATION-4.6.Z-SECURITY-REPORT.md`](REMEDIATION-4.6.Z-SECURITY-REPORT.md)
- Performance & Optimization Report: [`docs/REMEDIATION-4.6.Z-PERFORMANCE-REPORT.md`](REMEDIATION-4.6.Z-PERFORMANCE-REPORT.md)
- Permanent Regression Suite: `tests/test_4_6_z_remediation_suite.py` (15/15 PASS)

## 3. Agent Execution Report

All remediation waves (baseline bootstrap, compiler frontend/backend patches, runtime security hardening, `won mcp`/`won pkg` hardening, stdlib/tooling fixes, cold bootstrap Stage 0->1->2->3 convergence, regression/golden/selfhosted/release/ecosystem verification, benchmarking, and packaging) were executed directly by the primary engineering agent (`Self`) in sequential verified waves on the extracted full `WON-main` repository. No unspawned subagents are claimed. Protected repository assets (`VERSION`, `LICENSE`, `docs/assets/wontis.png`) were left untouched.
