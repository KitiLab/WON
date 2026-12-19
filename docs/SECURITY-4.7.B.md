# WON 4.7.B Security Advisory & Hardening Summary

This document summarizes the security controls verified in WON `4.7.B` (`VERSION = 4.7.0`).

## Resolved Security Findings

| ID | Area | Remediation | Verification |
|---|---|---|---|
| `SEC-01` | Stdlib Provenance | `won_rt_is_in_trusted_std` canonical `realpath` containment + per-module `from_trusted_stdlib` | Live test (`tests/test_4_7_b_soundness_suite.py`) |
| `SEC-02`, `SEC-03` | Capability Audit | Mapped all privileged `won_rt_*` runtime calls & mangled `string::string_from_arg` in `cap.won` | Live test (`WON-CAP-001`) |
| `SEC-04`, `SEC-05` | Sandbox Lockdown | Fail-closed `seal_lock_mask = 50` (`abort()` on failure), expanded seccomp denylist, ABI-gated Landlock v2/v3/v5 | Live seccomp test (`rc=-31`) + static Landlock audit |
| `CRYPTO-01` | CSPRNG | `won_rt_csprng_fill(NULL, n > 0)` returns `-1` (`0` for `n == 0`) | Live C11 test |
| `CRYPTO-02` | HMAC-SHA256 | Volatile `won_rt_secure_zero` on HMAC key/pad/digest buffers prior to free | Live ASAN/UBSAN test |
| `MEM-01`, `MEM-03` | Memory Safety | Reject partial moves out of `Drop` types (`WON-MEM-007`), structural auto-drop & sound move-zeroing | Live `wonc check` + ASAN/UBSAN/LSAN |
| `KATS-03` | Binary Hardening | Default Linux builds enable `-fPIE -pie -Wl,-z,relro,-z,now` across all opt levels | Live `readelf` verification |
| `MCP-01..09` | MCP Server | Overflow guards, JSON key/surrogate/control-char validation, bounded stdin, `lstat`+depth cap, UTF-8 sanitization, `FD_CLOEXEC`+`setpgid` | Live `test_4_7_a_mcp.py` (`26/26`) |
| `FV-01..06` | Formal Checker | Distinct bounds vars, operand binding, external obligation hash, arity/range checks, strict JSON | Live `test_checker.py` (`2+13`) |
| `STD-01..11` | Stdlib Parsers | HTTP request-line/body/deadline/status, JSON/CSV overflow & depth caps, regex global step/depth/escapes, strict Base64 & RFC 4122 UUID | Live `test_4_7_b_soundness_suite.py` |

## Residual Risk & Platform Notes

- **Landlock ABI**: On hosts where the Linux kernel reports Landlock ABI 0 (e.g., restricted container kernels), Landlock rules are skipped while seccomp-BPF remains active.
- **Non-Linux Platforms**: macOS (`arm64`/`x86_64`) and Windows hardening paths were audited statically; live binary verification in this release was executed on Linux `x86_64`.
