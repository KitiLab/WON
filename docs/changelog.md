# Changelog

All notable changes to the **WON Programming Language** (`KitiLab/WON`) are documented here.

---


## 4.7.B (`VERSION 4.7.0`) — Security, Soundness, Backend Parity & Performance

- **Security & Capability Provenance (`SEC-01..05`, `CRYPTO-01..02`)**: Canonical `realpath` trusted-stdlib provenance (`won_rt_is_in_trusted_std`), complete runtime & mangled-symbol capability mapping (`cap.won`), fail-closed `abort()` sandbox lockdown, expanded seccomp-BPF denylist & ABI-gated Landlock v2/v3/v5, null-safe `won_rt_csprng_fill`, and volatile HMAC buffer zeroization (`won_rt_secure_zero`).
- **Memory Safety & Drop Elaboration (`MEM-01..03`, `BUG-05`, `BUG-16`)**: Rejects partial moves out of `Drop` types (`WON-MEM-007`), adds structural auto-drop for structs owning `Drop` fields, fixes move-zeroing on `let`/`var`/`assign`/`return` (0 ASAN/UBSAN/LSAN errors), and fixes `let p = match ...` struct inference.
- **KATS/C11 Parity & Ergonomics (`KATS-02..03`, `BUG-02`, `BUG-06..09`, `BUG-11`)**: `while let` desugaring, KATS rvalue temporary borrow materialization & `String` f-string formatting, C11/KATS bool f-string parity, default Linux PIE + Full RELRO + `-D_GNU_SOURCE`, auto `#include "won_rt.h"` for `scope`/`spawn`, and concrete ref/ptr mismatch diagnostics.
- **MCP 2026-07-28 & Formal Verification (`MCP-01..09`, `FV-01..06`)**: Eliminated UAF stdout corruption in `won_test_snippet` (`&mut` out-params + UTF-8 sanitizer), hardened JSON parser & process supervision, and closed all 6 formal-verification checker soundness gaps.
- **Standard Library Hardening (`STD-01..11`)**: Hardened `std/net/http`, `std/json/json`, `std/text/csv`, `std/text/regex` (global step + depth cap + char-class escapes), `std/encoding/base64` (strict canonical RFC 4648), and `std/crypto/uuid` (strict RFC 4122 + `uuid_is_valid_v4`).
- **Reports**: [RELEASE-4.7.B-REPORT.md](RELEASE-4.7.B-REPORT.md) · [SECURITY-4.7.B.md](SECURITY-4.7.B.md) · [REMEDIATION-4.7.B-PERFORMANCE-REPORT.md](REMEDIATION-4.7.B-PERFORMANCE-REPORT.md).

## v4.7.A — Native MCP `2026-07-28`, Safe Stdlib Sandbox & Formal Verification Foundation

- **MCP `2026-07-28` Native Support**: Added `server/discover`, stateless per-request `_meta` negotiation, `structuredContent`, `-32022` unsupported-version errors, string/integer JSON-RPC `id` preservation, and structural JSON parsing—enabling OpenCode without `"protocol": "legacy"`.
- **Safe Pure-Stdlib Snippet Execution (`--allow-caps=stdlib`)**: `won_test_snippet` now runs vetted pure compute `std/` modules (`vec`, `hashmap`, `string`, `sha256`, `json`, `regex`, `toml`, etc.) under strict `seccomp-BPF` + `RLIMIT` + sanitized `envp`, while blocking `fs`, `net`, `process`, `env`, user `unsafe:`, and `#import` with `WON-CAP-001`.
- **Structured Tool Results**: `won_test_snippet`, `won_check`, and `won_seal_audit` preserve exit codes, separate `stdout`/`stderr`, and `won.cli/v1` JSON diagnostics with `isError: false` for normal compiler/runtime outcomes.
- **Native `won_stdlib_lookup`**: Replaced `grep` with pure C11 recursive `*.won` declaration search (`won_rt_stdlib_search`) with tokenized ranking (`hashmap_get` -> `hashmap_i64_get`) and zero `README.md` noise.
- **Formal Verification Foundation**: Added 8 architecture documents under `docs/architecture/formal-verification/` and an isolated `won.proof/v1` proof-certificate checker prototype in `experimental/formal_verify/`.
- See [docs/mcp.md](mcp.md) and [docs/RELEASE-4.7.A-REPORT.md](RELEASE-4.7.A-REPORT.md).

## `v4.7.0` — Z+ Security Hardening, Linear $O(N)$ Scaling & Plug-and-Play OpenCode MCP (2026-12-19)

Full technical breakdown: [4.7.0 Engineering & Security Report](RELEASE-4.7.0-ENGINEERING-REPORT.md).

### Security & Memory Soundness (15/15 Z+ Remediations)
- **Borrow Checker Escape Closure (`Z-CRIT-01..03`)**: Closed inner-scope reference escapes through multi-field struct literals, identity/wrapper call returns, and mutating container-store calls (`WON-MEM-003`) in `compiler/wonc/cfg/cfg.won` and `compiler/wonc/borrow/borrow.won`.
- **Default-Deny `seccomp-BPF` Allowlist (`Z-HIGH-04`)**: Upgraded `seal::lockdown_compute_only()` (`flags & 31 == 31`) from a syscall denylist to a strict default-deny BPF allowlist enforcing `W^X` on `mmap`/`mprotect` and read-only `prctl(PR_GET_SECCOMP)`.
- **MCP Sandbox & Path Hardening (`Z-HIGH-02`, `Z-HIGH-03`, `Z-LOW-01`)**: Fixed `won_rt_exec_bin_timeout` >64 KB stdout pipe-full deadlock via continuous `sink[4096]` draining (`[output truncated]` marker) + `RLIMIT_AS=256 MiB` + `RLIMIT_FSIZE=0`; enforced canonical `realpath()` workspace containment in `won_seal_audit`; replaced `won_rt_mkdtemp_0700` suffix with 64-bit OS CSPRNG hex.
- **KATS NOVA & Type Soundness (`Z-HIGH-01`, `Z-MED-01..03`)**: Fixed `op_const_f64()` `uses_a` bug (`WON-NAT-003`), added generic recursive by-value struct cycle detection (`Boxless[Rec]` -> `WON-TYP-005`), added branchless `INT32_MIN / -1` guard & bit-width shift masking in KATS lowering, and enabled Linux Full RELRO (`-Wl,-z,relro,-z,now` + `ET_DYN` PIE).
- **Runtime, HTTP & Collections Hardening (`Z-HIGH-05`, `Z-MED-04..06`)**: Added `MADV_WIPEONFORK` to `SecretVault` allocations on Linux; added `http::http_read_request_timeout(fd, deadline_ms)` (`10,000 ms` default via `SO_RCVTIMEO` + monotonic deadline) and `400` rejection of `Transfer-Encoding` and duplicate `Content-Length` headers in `std/net/http.won`; added per-map 64-bit CSPRNG seeding to `HashMap` and `HashMapI64`; checked `string_reserve` + NUL termination in `std/crypto/uuid.won`.

### Performance & Compiler Scaling
- **~37× Linear $O(N)$ Frontend Scaling**: Replaced quadratic scans in `symbols.won` (open-addressed hash tables), `tir.won` (monotonic `drop_cursor`), and `borrow.won` (per-function edge slice `[f_est, e_cur)`). `wonc check` on 1,800 functions (10,802 lines) dropped to **`31.2 ms`** (`1.95×` for `2.00×` input).
- **1,000/1,000 Differential Fuzz Parity**: Expanded `tests/fuzz/diff_kats_c11.py` with `f64` NaN/Inf/signed-zero and `i32` shift/`INT32_MIN / -1` cases — `1,000/1,000` passed (`--release`, `seed=470`).

### AI-Native & Toolchain DX
- **Plug-and-Play OpenCode `won mcp`**: Added unbuffered stdio + explicit `fflush` after every JSON-RPC reply (`0.5 ms` piped `initialize`, removing the `stdbuf -o0` wrapper), automatic `protocolVersion` negotiation (removing `"protocol": "legacy"`), and `$WON_HOME/std` -> `$HOME/.won/std` -> `./std` auto-discovery (removing repo `cwd`).
- **Strict Clang C11 & Installer Fixes**: Unconditionally declared `realpath` on POSIX for Clang 16+ `-Werror=implicit-function-declaration`, passed `WON_HOME` during `install.sh` Stage-2 source builds, and updated CI version assertions (`tools/test_native_won_cli.py`, `tests/test_4_6_z_swarm_suite.py`).

---

## `v4.6.0` / `4.6.Z-nova` — Silicon + Kernel Seal, Native `won mcp` & Universal Editor/OS Integration (2026-12-18)

Full reports: [4.6.Z Engineering Report](RELEASE-4.6.Z-REPORT.md) · [4.6.Z Security Audit](REMEDIATION-4.6.Z-SECURITY-REPORT.md) · [4.6.Z Performance Report](REMEDIATION-4.6.Z-PERFORMANCE-REPORT.md).

- **Native `won mcp` & AI Core**: Built-in stdio JSON-RPC 2.0 MCP server (`won_stdlib_lookup`, `won_check`, `won_seal_audit`, `won_test_snippet`), CI-enforced zero-drift `ai/won.gbnf` + `docs/llms.txt` + `docs/llms-full.txt`, 4-gate `won lib-verify`, `won pkg`, and `won bindgen`.
- **Silicon + Kernel Seal (`std::security::seal`)**: Hardware Intel MPK/PKU `SecretVault` (`mlock` + `MADV_DONTDUMP` + `WRPKRU` / `PROT_NONE`), Linux 6.10+ `mseal()`, `seccomp-bpf` + Landlock LSM profiles, and `--seal-caps`.
- **59-Module Zero-`unsafe` Stdlib & Flagship Apps**: Added `std::text::regex`, `std::encoding::{toml,yaml}`, `std::net::ws`, plus flagship apps `wonsandbox` and `wonlogd`.
- **4.6.Z Remediation**: Remediated all 15 independent audit findings across borrow checking (`WON-MEM-001..006`), recursive enum rejection (`WON-TYP-005`), KATS verification, and runtime hardening.
- **Universal Editor & OS Integration**: Automatic `.won` MIME/icon setup on Linux (XDG) and macOS (Finder UTI + `.icns`) plus 7 editor integrations (`vscode`, `zed`, `neovim`, `helix`, `emacs`, `sublime`, `jetbrains`) and `tree-sitter-won`.

---

## `v4.4.0` – `v4.5.1` — KATS NOVA Native Backend & 4-Target Cross-Assembly

- Default **KATS NOVA** SSA + SIMD native backend for Linux & macOS (`x86_64` & `aarch64`), self-hosted `x86_enc.won` ELF64 encoder, DWARF `--debug` sections, loop-depth-weighted 12-GPR register allocation, 64-byte (`4× v128`) SSE2/NEON vectorization, 16-way SwissTable SIMD, and 2 MB THP allocator.
- Achieved 3-stage bit-identical self-hosted convergence (`Stage 1 == Stage 2 == Stage 3`) with ~10 ms native builds and ~10 KB stripped binaries.

---

## `v4.0.0` – `v4.3.0` — Self-Hosted `wonc` & Go-Free Cold Bootstrap

- Completed 100% self-hosted compiler (`compiler/wonc/`) and native `won` CLI (`compiler/won/`), removing all Go and Python runtime dependencies from the toolchain.
- Introduced `bootstrap/seed/wonc.won.c` for zero-binary cold bootstrapping from any C11 compiler.

---

## `v1.0.0` – `v3.3.0` — Language Foundation, Ownership/NLL & Interop

- Established Pythonic indentation-based syntax, affine ownership & NLL borrow checking, deterministic `Drop`, trait-bounded generics, exhaustive payload-enum `match`, `won lsp`, `won.graph/v1`, and zero-copy CPython / Arrow / DLPack interoperability.
