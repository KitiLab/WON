# WON 4.7.B Release Report — Security, Soundness, Backend Parity & Performance

- **Numeric Toolchain Version (`VERSION`)**: `4.7.0` (preserved for semver CI compatibility)
- **Milestone Identifier**: `4.7.B` (`won version`, MCP `serverInfo.version: "4.7.B"`)
- **Bootstrap Convergence**: 3-stage strict C11 (`cc -std=c11 -D_GNU_SOURCE -Werror=implicit-function-declaration -O2`) — **Stage 2 == Stage 3 bit-identical** (`sha256: eb7ee4133c9d52387b075c3287b764032f10168a110decfd2ad9c1527f2ad7b9`)
- **Platform Verified Live**: Linux `x86_64` (macOS/`arm64` and host-kernel Landlock ABI > 0 remain static-only on this Linux `x86_64` host)

## Executive Summary

WON `4.7.B` remediates the full security, memory-safety, formal-verification, MCP, backend-parity, and standard-library audit alongside empirical compiler defects discovered during real-world production builds (`wonbot` crawler). Every compiler, runtime, and stdlib fix is backed by live regression tests (including AddressSanitizer, UndefinedBehaviorSanitizer, and LeakSanitizer) and 3-stage self-hosting convergence.

## Key Engineering Improvements

### 1. Security, Capability Provenance & Lockdown (`SEC-01..05`, `CRYPTO-01..02`)
- **Canonical Stdlib Provenance (`SEC-01`)**: `won_rt_is_in_trusted_std` in `std/runtime/won_rt.h` verifies canonical `realpath` containment within `$WON_HOME/std`, `$HOME/.won/std`, or the official `./std` tree; `compiler/wonc/modules/loader.won` tracks per-module `from_trusted_stdlib` and blocks spoofed `std/...` paths in attacker-controlled working directories with `WON-CAP-001`.
- **Complete Runtime & Mangled Symbol Capability Audit (`SEC-02`, `SEC-03`)**: All privileged `won_rt_*` symbols (`won_rt_exec_bin_timeout{,_ex}`, `won_rt_fs_chmod_0600`, `won_rt_mkdtemp_0700`, `won_rt_rmdir_path`, `won_rt_is_safe_owned_file`, `won_rt_realpath_in_workspace`, `won_rt_stdlib_search`, `won_rt_cache_dir`, `won_rt_is_in_trusted_std`, `won_rt_exe_path`, Arrow/DLPack bridges) and mangled `string::string_from_arg` (`__won_mod_std_strings_string__string_from_arg`) are classified in `compiler/wonc/security/cap.won`.
- **Fail-Closed Sandbox Lockdown (`SEC-04`, `SEC-05`)**: Sealed builds set abort-on-failure (`seal_lock_mask = 50`) and emit `if (won_rt_lockdown(...) != 0) abort();`. Partial-capability seccomp denylists cover `io_uring`, `open_by_handle_at`, `ftruncate`, `splice`, `sendfile`, `recvmsg`, `sendmmsg`, and `setsockopt`, with ABI-gated Landlock v2/v3/v5 flags.
- **Cryptographic Hardening (`CRYPTO-01`, `CRYPTO-02`)**: `won_rt_csprng_fill(NULL, n > 0)` returns `-1` (`0` for `n == 0`); `std/crypto/sha256.won` volatile-zeroizes (`won_rt_secure_zero`) HMAC key, inner/outer pad, and intermediate digest buffers before freeing.

### 2. Memory Safety, Ownership & Drop Elaboration (`MEM-01..03`, `BUG-05`, `BUG-16`)
- **No Partial Moves Out of `Drop` Types (`MEM-01`)**: `types.won`, `checker.won`, `cfg.won`, and `borrow.won` track `impl Drop` on structs/enums and reject partial field moves out of `Drop` types with `WON-MEM-007` (Rust E0509 semantics).
- **Sound Move Zeroing & Structural Auto-Drop (`MEM-03`, `BUG-16`)**: `compiler/wonc/codegen/c11.won` emits synthetic `S__Drop__drop` destructors for structs owning `Drop` fields (such as `String`), suppresses dropping locals moved into `return` struct literals / enum constructors (`emit_drops_from_ret`), and zeroes moved-from locals on `let`/`var`/`assign` (`emit_zero_moved_drops`). Verified with **0 ASAN, 0 UBSAN, and 0 LSAN errors** on structs owning `String` fields returned by value and moved across locals.
- **`match` Expression Type Inference (`BUG-05`)**: `let p = match ...` infers concrete struct types across all non-diverging match arms instead of falling back to `int64_t`.

### 3. KATS / C11 Backend Parity, Hardening & Ergonomics (`KATS-02..03`, `BUG-02`, `BUG-06..09`, `BUG-11`)
- **`while let` Support (`BUG-02`)**: `parser.won` and `checker.won` desugar `while let PAT = EXPR: BODY` with synthetic wildcard exhaustiveness handling.
- **KATS Temporary Borrow Materialization (`BUG-06`)**: `compiler/wonc/codegen/kats/lower.won` materializes rvalue temporaries to hidden stack slots instead of failing with `WON-NAT-001: unsupported lvalue`.
- **Owned `String` f-String Formatting (`BUG-07`) & Bool Parity (`KATS-02`)**: KATS formats owned `String` structs via `ext_pstr`, and C11 wraps f-string comparisons with `(bool)(...)` so both backends print `true`/`false` identically.
- **Default Hardening & Headers (`KATS-03`, `BUG-08`, `BUG-09`)**: Default Linux builds now enable `-D_GNU_SOURCE`, `-fPIE -pie`, and Full RELRO (`-Wl,-z,relro,-z,now`); C11 auto-includes `won_rt.h` when `scope`/`spawn` are used.
- **Concrete Diagnostics (`BUG-11`)**: Type mismatch messages report concrete pointees (`&str`, `&mut String`, `*const u8`, etc.) rather than generic `&T`.

### 4. MCP 2026-07-28 & Formal Verification Hardening (`MCP-01..09`, `FV-01..06`)
- **MCP Protocol & Sandbox (`MCP-01..09`)**: Eliminated `MCP-08` UAF stdout corruption via `&mut` out-params and UTF-8 sanitization (`U+FFFD`), added `i64` overflow guards (`MCP-01`), key unescaping + UTF-16 surrogate pair decoding + raw control-char rejection (`MCP-03`), bounded stdin reads (`MCP-06`), `lstat()` + depth cap 16 in `won_stdlib_lookup` (`MCP-07`), and `FD_CLOEXEC` + parent `setpgid` (`MCP-09`).
- **Formal Verification Checker (`FV-01..06`)**: Enforced `index_var != len_var`, direct `bounds_ref` operand binding, mandatory external `expected_obligation_sha256`, exact opcode arities + `i64` bounds, strict JSON rejecting duplicate keys and `NaN`/`Infinity`, and `ProofError` wrapping for all malformed inputs.

### 5. Standard Library Hardening (`STD-01..11`)
- **`std/net/http.won` (`STD-01..04`)**: Bounded request-line `sp1`/`sp2` to `req_line_end`, truncated trailing bodies when `Content-Length == 0`, enforced total deadline during body reads, and validated HTTP response status codes (`100..599`).
- **`std/json/json.won` & `std/text/csv.won` (`STD-06..07`)**: Added signed `i64` overflow checks in `query_path`/`csv_parse_i64` and depth caps (`128`) in `pretty_rec`.
- **`std/text/regex.won` (`STD-09`)**: Enforced global step cap across `find_start`, added recursion depth cap (`256`), and supported `[\]]`/`[\d]`/`[\w]`/`[\s]` escapes inside character classes.
- **`std/encoding/base64.won` (`STD-10`) & `std/crypto/uuid.won` (`STD-11`)**: Enforced strict canonical RFC 4648 decoding (rejecting `AA==AA==`, non-multiple-of-4 lengths, and non-zero trailing pad bits) and strict RFC 4122 version/variant nibble validation (plus `uuid_is_valid_v4`).

## Verification Matrix (Live on Linux `x86_64`)

| Suite | Result |
|---|---|
| 3-Stage Strict C11 Convergence (`Stage 2 == Stage 3`) | **PASS** (bit-identical SHA-256) |
| `tests/test_4_7_b_soundness_suite.py` (incl. ASAN/UBSAN/LSAN) | **12 / 12 PASS** |
| `tests/test_4_7_a_mcp.py` | **26 / 26 PASS** |
| `tests/test_4_7_0_security_suite.py` | **15 / 15 PASS** |
| `experimental/formal_verify/test_checker.py` | **2 positive + 13 negative PASS** |
| `tools/test_native_won_cli.py` | **PASS** |
| `tools/check_markdown_links.py` | **0 broken links** |
| `tools/gen_ai_specs.py --check` | **OK (29 keywords, 59 std modules, 511 pub fns)** |
