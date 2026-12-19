# WON 4.7.0 — Z+ Security, Linear Scaling & OpenCode MCP Engineering Report

**Release**: `v4.7.0` (Edition 2026)  
**Baseline**: `v4.6.0` (`4.6.Z3`, Stage 1/3 SHA-256 `8427070da27e4d47f200ca596e83810fe3f72449ebe71f04b9322a077f96517f`)  
**Verification Platform**: Live execution on **Linux `x86_64`** (cold 3-stage self-hosted bootstrap, security suite, swarm suite, 1,000-program KATS vs C11 differential fuzzer). macOS (`x86_64`/`arm64`) and Linux `arm64` paths were statically audited and preserve cross-platform guards (`#if defined(__linux__)`, `#if defined(__APPLE__)`).

---

## 1. Executive Summary

WON `4.7.0` delivers four major engineering upgrades:

1. **15/15 Z+ Security & Soundness Remediations (`Z-CRIT-01..03`, `Z-HIGH-01..05`, `Z-MED-01..06`, `Z-LOW-01`)**: Closed every borrow-checker escape hole, KATS `f64` and `i32` semantic divergence, MCP subprocess pipe deadlock and symlink traversal, seccomp-BPF default-allow bypass, HTTP Slowloris/smuggling vectors, HashMap HashDoS, and `SecretVault` fork-inheritance exposure.
2. **Plug-and-Play OpenCode `won mcp`**: Eliminated the `stdbuf -o0` wrapper, `"protocol": "legacy"`, and `cwd` workarounds via unbuffered stdio + explicit `fflush`, automatic `protocolVersion` negotiation, and `$WON_HOME/std` -> `$HOME/.won/std` -> `./std` auto-discovery.
3. **~37× Frontend Scaling Win ($O(N^2) \to O(N)$)**: Replaced three quadratic scans in `symbols.won`, `tir.won`, and `borrow.won`, bringing `wonc check` on 10,802 lines (`1,800` functions) down to **31.2 ms** with textbook linear scaling (`31.2 ms / 16.0 ms = 1.95×` for `2.00×` input).
4. **100% Bit-Identical 3-Stage Cold Bootstrap & 1,000/1,000 Differential Fuzz Parity**: Regenerated `bootstrap/seed/wonc.won.c` and verified `Stage 1 == Stage 2 == Stage 3` convergence plus `1,000/1,000` KATS NOVA vs C11 differential equivalence (`--release`, `seed=470`).

---

## 2. Z+ Security & Soundness Remediation Matrix (15/15 Verified)

| ID | Severity | Area / Files | Root Cause & Fix | Verification |
|---|---|---|---|---|
| **Z-CRIT-01** | Critical | `compiler/wonc/cfg/cfg.won`, `borrow/borrow.won` | Reference stored in struct literal escaped inner scope when multi-field `nk_struct_lit` overwrote temp origin. Added `ast_type_has_ref`, multi-field ref origin preservation, and deepest `origin_local` tracking. | `test_4_7_0_security_suite.py` (`WON-MEM-003`) |
| **Z-CRIT-02** | Critical | `compiler/wonc/cfg/cfg.won`, `borrow/borrow.won` | Reference returned through an identity/wrapper call lost its origin loan. Added ref-preserving call temp propagation and conditional loan retention on `op_call`. | `test_4_7_0_security_suite.py` (`WON-MEM-003`) |
| **Z-CRIT-03** | Critical | `compiler/wonc/cfg/cfg.won`, `borrow/borrow.won` | Reference stored into an outer-scope container via mutating call (`push(&mut out, &inner)`) escaped scope. Added `op_call_store_ref()` CFG op and borrow-checker scope check. | `test_4_7_0_security_suite.py` (`WON-MEM-003`) |
| **Z-HIGH-01** | High | `compiler/wonc/codegen/kats/verify.won` | `op_const_f64()` fell inside `[op_udiv(), op_f64_to_int()]` in `uses_a`, misreading `0.0` bits as SSA `v0` before definition (`WON-NAT-003`). Excluded `op_const_f64()` from `uses_a`. | `test_4_7_0_security_suite.py` + 1,000/1,000 diff fuzz |
| **Z-HIGH-02** | High | `std/runtime/won_rt.h` (`won_rt_exec_bin_timeout`) | Subprocess flooding >64 KB stdout could deadlock the pipe or exhaust host memory/disk. Added continuous `sink[4096]` drain with `[output truncated]` marker plus `RLIMIT_AS=256 MiB` and `RLIMIT_FSIZE=0`. | `test_4_7_0_security_suite.py` (>120 KB flood drained in `20 ms`) |
| **Z-HIGH-03** | High | `std/runtime/won_rt.h`, `compiler/won/main.won` | `won_seal_audit` lexical path check could be bypassed via workspace symlinks. Added `won_rt_realpath_in_workspace()` canonical containment check. | `test_4_7_0_security_suite.py` (symlink escape rejected) |
| **Z-HIGH-04** | High | `std/runtime/won_rt.h` (`won_rt_lockdown`) | Strict compute-only lockdown (`flags & 31 == 31`) used a denylist instead of default-deny. Replaced with a strict default-deny seccomp-BPF allowlist (enforcing `W^X` on `mmap`/`mprotect` and read-only `prctl(PR_GET_SECCOMP)`). | `test_4_7_0_security_suite.py` (`openat` killed with `SIGSYS`, `rc=-31`) & `wonsandbox` |
| **Z-HIGH-05** | High | `std/crypto/uuid.won` | Unchecked `string_reserve` and missing trailing NUL in `uuid_v4()`. Checked reservation return and explicitly wrote trailing NUL byte. | `test_4_7_0_security_suite.py` |
| **Z-MED-01** | Medium | `compiler/wonc/checker/checker.won` | Generic recursive by-value structs (`struct Boxless[T]: val: T` with `struct Rec: inner: Boxless[Rec]`) bypassed cycle detection. Added `ast_type_reaches_cycle` / `struct_stores_tparam_by_val` -> `WON-TYP-005`. | `test_4_7_0_security_suite.py` (`WON-TYP-005`) |
| **Z-MED-02** | Medium | `compiler/wonc/codegen/kats/lower.won` | `i32` shift counts >=32 and `INT32_MIN / -1` (`% -1`) diverged between KATS and C11 (x86 `SIGFPE`). Added branchless divisor guard and bit-width shift masking (`& 31`, `& 15`, `& 7`). | `test_4_7_0_security_suite.py` + 1,000/1,000 diff fuzz |
| **Z-MED-03** | Medium | `compiler/wonc/toolchain/driver.won` | Linux `--hardened` and KATS links lacked Full RELRO. Added `-Wl,-z,relro,-z,now` on Linux (verifying `ET_DYN` PIE + `GNU_RELRO` + `BIND_NOW`). | `test_4_7_0_security_suite.py` (`readelf` check) |
| **Z-MED-04** | Medium | `std/runtime/won_rt.h` (`won_rt_vault_alloc`) | `SecretVault` pages could be inherited across `fork()`. Added `madvise(..., MADV_WIPEONFORK)` on Linux. | `test_4_7_0_security_suite.py` |
| **Z-MED-05** | Medium | `std/net/http.won` | HTTP header reader lacked per-socket timeout/total deadline and accepted `Transfer-Encoding` / duplicate `Content-Length`. Added `http_read_request_timeout(fd, deadline_ms)` (`10,000 ms` default), `SO_RCVTIMEO`, monotonic deadline, and `400` smuggling rejection. | `test_4_7_0_security_suite.py` (Slowloris aborted in `450 ms`; TE/dup-CL -> `400`) |
| **Z-MED-06** | Medium | `std/collections/hashmap.won` | Deterministic hash function was vulnerable to HashDoS collision flooding. Added per-map 64-bit CSPRNG `seed` (`won_rt_csprng_u64()`) mixed into `HashMapI64` and `HashMap[K, V]`. | `test_4_7_0_security_suite.py` |
| **Z-LOW-01** | Low | `std/runtime/won_rt.h` (`won_rt_mkdtemp_0700`) | Predictable temp directory naming. Replaced with 64-bit CSPRNG hex suffix (`won_rt_csprng_fill`) under mode `0700`. | `test_4_7_0_security_suite.py` |

---

## 3. Plug-and-Play OpenCode `won mcp`

In `4.6.0`, piping `won mcp` into OpenCode required a `stdbuf -o0` wrapper, `"protocol": "legacy"`, and `"cwd"` pointing at the WON repository. In `4.7.0`, `won mcp` works out of the box from any directory:

- **Unbuffered Stdio**: Calls `won_rt_stdout_unbuf()` at startup and `won_rt_stdout_flush()` after every JSON-RPC reply (piped `initialize` responds in **0.5 ms** without `stdbuf`).
- **Protocol Negotiation**: Echoes valid client `protocolVersion` headers (such as `2025-03-26`), defaulting to `2024-11-05`.
- **Automatic `std/` Discovery**: Resolves `$WON_HOME/std` -> `$HOME/.won/std` -> `./std`, so `won_stdlib_lookup` works from any project directory (`13.5 ms` off-repo).

Minimal `~/.config/opencode/opencode.json`:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "won": {
        "type": "local",
        "command": ["/home/<you>/.won/bin/won", "mcp"]
      }
    }
  }
}
```

---

## 4. Frontend Linear Scaling Proof ($O(N^2) \to O(N)$)

Eliminated three quadratic hotspots:
1. `compiler/wonc/symbols/symbols.won`: Replaced linear symbol scans with $O(1)$ open-addressed hash tables.
2. `compiler/wonc/tir/tir.won`: Replaced per-statement drop scans in `lower_cfg_to_tir` with a monotonic `drop_cursor`.
3. `compiler/wonc/borrow/borrow.won`: Restricted edge iteration to each function's `[f_est, e_cur)` slice instead of scanning `0..pc.edge_count` for every block.

Measured `wonc check` latency (Linux `x86_64`):

| Program Size | `4.6.0` Baseline | `4.7.0` (`O(N)`) | Speedup |
|---|---:|---:|---:|
| `300` fns (`1,802` lines) | `19.0 ms` | **`6.4 ms`** | `3.0×` |
| `900` fns (`5,402` lines) | `138.0 ms` | **`16.0 ms`** | `8.6×` |
| `1,800` fns (`10,802` lines) | `~1,151 ms` (12.6k-line baseline) / `452 ms` (post-symbols) | **`31.2 ms`** | **`~37×`** (`1.95×` for `2.00×` input) |

---

## 5. Verification & 3-Stage Cold-Bootstrap Convergence

All verification gates passed on Linux `x86_64`:

- **Cold 3-Stage Self-Hosted Bootstrap (`bootstrap/seed/wonc.won.c` -> Stage 1 -> Stage 2 -> Stage 3)**:
  - **Stage 1 SHA-256**: `e56dc1cb0becc677d63b3eaa5ab48ef9444eaeba2a31f5acb5ae6047088d0e46`
  - **Stage 2 SHA-256**: `e56dc1cb0becc677d63b3eaa5ab48ef9444eaeba2a31f5acb5ae6047088d0e46`
  - **Stage 3 SHA-256**: `e56dc1cb0becc677d63b3eaa5ab48ef9444eaeba2a31f5acb5ae6047088d0e46`
  - **`won` CLI SHA-256**: `4ada93be8d5800185c4109976f789e7326e7f3d3c1137d124dec1c4f40154066`
- **Test Suites**:
  - `tests/test_4_7_0_security_suite.py`: **15/15 Z+ findings + OpenCode MCP PASSED**
  - `tests/fuzz/diff_kats_c11.py --count 1000 --release --seed 470`: **1,000/1,000 PASSED** (includes `f64` NaN/Inf/signed-zero & `i32` shift/`INT32_MIN / -1`)
  - `tests/test_4_6_z_remediation_suite.py`: **15/15 PASSED** (`0.36 s`)
  - `tests/test_4_6_z_swarm_suite.py`: **ALL 4 PHASES PASSED** (`won mcp`, `gen_ai_specs.py --check`, `won lib-verify`, `wonsandbox`, `wonlogd`)
  - `tests/runtime/test_won_rt.c`: **TEST_WON_RT_PASS**
  - `tests/test_check_markdown_links.py`: **9/9 PASSED**
  - `tools/gen_ai_specs.py --check`: `[OK] AI specs in sync (29 keywords, 59 std modules, 510 pub fns).`
