# WON Security & Sandboxing Model

> **Document Status**: `IMPLEMENTED` (Phase 4 core security, capability audit, hardened builds & process hardening; Landlock/Seatbelt kernel profiles `PLANNED`)  
> **Author**: KitiLab Engineering  
> **Last Updated**: 2026-12-18 (v4.6.0 — 63/63 Audit Hardening + Silicon & Kernel Seal)

---

## 1. Security Architecture Overview

The security model of WON addresses threats at three levels:
1. **Memory Corruption Vulnerabilities**: Mitigated by the compile-time ownership-lite safety system.
2. **Supply Chain & Foreign Code Risks**: Mitigated by explicit capability summaries and foreign C library audits.
3. **Runtime Privilege Exploits**: Mitigated by planned OS-level sandboxing.

---

## 2. Compile-Time Capability Summaries

Modern software architectures suffer from opaque dependencies: importing a minor utility package may secretly open network sockets or read local credentials.

WON addresses this through **Compile-Time Capability Tracking**:
- **Capability Tags**: The compiler analyzes the call graph to deduce the external capabilities invoked by each module:
  - `cap::fs_read`, `cap::fs_write`
  - `cap::net_connect`, `cap::net_listen`
  - `cap::env_read`
  - `cap::exec`
  - `cap::unsafe_ffi`
- **Capability Manifest**: A module's public contract can declare permitted capabilities. If a dependency attempts an undeclared action (e.g. a string parser attempting network I/O), compilation fails.

---

## 3. Unsafe Isolation Boundaries

The `unsafe` keyword in WON is an explicit trust boundary:
- Safe code is statically proven free of data races, use-after-free, double-free, and buffer overflows.
- All raw pointer arithmetic, arbitrary type casting (`transmute`), and foreign C calls must reside inside `unsafe { ... }` blocks.
- **Audit Reports**: The compiler command `won audit` lists all `unsafe` blocks, foreign C symbols, and raw pointer dereferences across the entire dependency graph in JSON format.

---

## 4. Foreign C Library Defense

Because WON enables direct C library inclusion (`#import <header.h>`), external C code presents the largest surface for memory vulnerabilities.

Security principles for C interoperability:
1. **Header Sandboxing**: Header parsing is performed in a restricted parser pass that rejects arbitrary preprocessor code execution.
2. **Safe Wrapper Enforcement**: Direct C calls remain `unsafe`. Standard library bindings encapsulate foreign handles inside safe types that enforce correct initialization and deallocation.
3. **Hardened Compiler Flags**: Generated C code is compiled with modern defensive flags:
   - Stack smashing protection (`-fstack-protector-strong`)
   - Control-flow integrity (`-fcf-protection`)
   - Fortified source functions (`-D_FORTIFY_SOURCE=3`)
   - Position-Independent Executables (`-fPIE -pie`)

---

## 5. OS Sandboxing Integration (Planned)

In Phase 4, the WON runtime will provide optional declarative sandboxing primitives utilizing kernel-level isolation:
- **Linux**: Integration with Linux Landlock LSM and seccomp-bpf to restrict filesystem and syscall access.
- **OpenBSD**: Native support for `pledge(2)` and `unveil(2)`.
- **macOS / Windows**: Support for sandbox profiles and AppContainers.


---

## 6. v4.5.0 Security & Soundness Audit Hardening (63/63 Remediated)

WON `v4.5.0` remediates all **63 findings** (20 Critical, 29 High, 13 Medium, 1 Low) identified during the full source audit of the self-hosted compiler, KATS native backend, C11 runtime/stdlib, and CI/installer toolchain:

1. **Toolchain, Installer & CI Supply Chain**: Replaced predictable `/tmp/` cache files with per-user `0700` `O_NOFOLLOW` SHA-256-keyed caches; removed CWD `dist/bin/wonc` and `std/` hijacking in favor of trusted `WON_HOME` / executable-relative roots; added strict CLI/package/TOML/bridge input validation; hardened `install.sh` (version pinning, HTTPS enforcement, checksum/temp-dir safety); and SHA-pinned GitHub Actions workflows.
2. **KATS Native Backend Soundness**: Fixed signed loop bounds in SIMD auto-vectorization, restricted recursion specialization to pure single-parameter functions, preserved trapping/infinite loops in empty-loop elimination, fixed 128-bit `v128` spill/reload and `paddq` register clobbering, invalidated GVN store-to-load forwarding on `op_slot_store`, guarded `INT64_MIN / -1`, fixed x86-64 IEEE-754 NaN `fcmp` and `ctz(0)`, fixed stack-passed `f32` ABI and AArch64 `v128` offset validation, and tightened regalloc/IR verifier checks.
3. **C11 Runtime & Standard Library Memory Safety**: Hardened `won_rt_fstr_*` against integer overflow and OOM `NULL` dereferences; eliminated `Drop` double-free/UAF in `HashMap` and `Vec` (`get_ref()`, safe `contains()`); guarded `BumpArena` index overflow, `SlotPool` free-list desync, and `sync` OOM/channel capacity overflow; fixed DLPack v1.0 `dtype` handling, atomic Arrow release + `offset`, and idempotent FFI `Drop`; added `MSG_NOSIGNAL`/`SO_NOSIGPIPE` to TCP send; and blocked HTTP header injection and request smuggling in `std::net::http`.
4. **Compiler Frontend, Ownership & Capability Enforcement**: Closed `String` <-> struct `can_assign` confusion, locked down `as` casts in safe code, enforced dynamic `#import <...>` `unsafe` FFI gating, added recursive place mutability checks (`&mut` and nested fields), restricted `Copy` on payload enums while preserving conditional `Copy` for `Option[T]`/`Result[T, E]`, tightened NLL temp-origin/exit-state/tuple-drop tracking and fixpoint convergence, unified capability auditing across calls/aliases/paths, enforced strict radix/overflow literal checks, and added a 256-level parser recursion depth cap.

## 7. v4.5.0 Deep Audit & Verification Hardening

Building on the v4.4.x foundation, `v4.5.0` adds targeted security, ABI, and verification hardening across the runtime, compiler, toolchain, and stdlib:

- **Allocator & Runtime Bounds:** Guards `won_rt_alloc`/`won_rt_realloc` against `> PTRDIFF_MAX` and `won_rt_hp_round2m` wraparound; enforces embedded NUL-byte rejection and `open(O_NOFOLLOW | O_CLOEXEC)` + `fchmod()` in Wave 1 path security helpers; adds `EINTR` retry loops in `won_rt_exec` and overflow checks across `won_rt_f64_matmul`, `won_gpu_dispatch_matmul_f32`, `won_dlpack_export_*`, and `won_rt_read_stdin_line` (64 MiB cap).
- **Darwin ARM64 ABI & Zero-UB Arithmetic:** Expands Darwin AAPCS64 stack-varargs handling across standard C/POSIX variadic externs (`printf`, `fprintf`, `sprintf`, `snprintf`, `open`, `openat`, `fcntl`, `ioctl`, `curl_easy_setopt`, etc.); adds deterministic ARM64 division-by-zero and `INT64_MIN / -1` trap guards; removes signed-overflow UB in `parse_int_lit`.
- **Toolchain, LSP & Supply Chain:** Caps Python LSP `Content-Length` at 16 MiB with workspace-root `file://` confinement; allowlists trusted Xcode/CLT prefixes for macOS tool caching; uses full 64-char SHA-256 `.o` cache keys; blocks `@response-file`, leading `-`, and embedded NUL arguments in `driver.won`; pins release-note `install.sh` URLs to immutable release tags and hardens tar extraction against device/FIFO entries.
- **Continuous Verification:** Wires a permanent ASan+UBSan C runtime regression binary (`tests/runtime/test_won_rt.c`) and a 30-program differential KATS-vs-C11 fuzzer (`tests/fuzz/diff_kats_c11.py`) directly into `tools/verify_all.sh`.

---

## WON Silicon + Kernel Seal (`std::security::seal` & `--seal-caps`)

Introduced in **v4.6.0**, WON provides layered, testable memory and process isolation built directly into the language and standard library ("OpenBSD `pledge`/`unveil` for Linux, built into the language"):

1. **`SecretVault` (Memory-Disclosure Defense)**: Allocates `mlock` + `MADV_DONTDUMP` memory protected by hardware **Intel MPK/PKU (`WRPKRU`)** per-thread keys (`~25.5 ns/op` on PKU-capable CPUs) with a spinlock-serialized `mprotect(PROT_NONE)` fallback on non-PKU CPUs. Stops out-of-bounds reads, Heartbleed-style leaks, and core-dump exfiltration. Note that on the `PROT_NONE` fallback, `mprotect` is process-wide during the brief ~1 µs copy window; use `seal::require(seal::cap_pku())` when hardware per-thread isolation is mandatory.
2. **Immutable Pages (`seal::mseal_ro`)**: Permanently seals read-only pages via Linux 6.10+ `mseal()`, blocking `mprotect(RW)` and `munmap()` with `EPERM`.
3. **Granular Kernel Lockdown (`seccomp-bpf` + Landlock LSM)**: Rather than an all-or-nothing switch, `std::security::seal` provides profiles (`lockdown_compute_only`, `lockdown_network_server`, `lockdown_cli_tool`), custom bitmasks (`lock_no_exec`, `lock_wx`, `lock_no_net`, `lock_no_fs`, `lock_no_ptrace`), and Landlock directory/TCP port allow-lists (`landlock_allow_dir`, `landlock_allow_tcp_port`).
4. **Fail-Closed Probing (`seal::status()`, `seal::require()`)**: Programs can inspect active kernel/hardware guarantees at runtime and fail closed (`seal::require_or_abort`) instead of silently downgrading.
5. **Compiler-Driven Capability Sealing (`--seal-caps`)**: Passing `--seal-caps` to `wonc build` translates the program's statically audited or manifest-allowed capabilities (`--allow-caps=...`) directly into a startup seccomp-bpf lockdown emitted into the binary on both KATS native and C11 backends.

Verify hardware and kernel enforcement on your host with:

```bash
bash tools/test_silicon_seal.sh
```
