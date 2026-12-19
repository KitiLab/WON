# WON Security Model & Silicon + Kernel Seal

> **Status**: `IMPLEMENTED` (`v4.7.0` KATS NOVA — 15/15 Z+ Hardened, Edition 2026)  
> **Scope**: Linux (`x86_64`, `aarch64`) & macOS (`x86_64`, `aarch64`) · **63/63** Security & Soundness Audit Findings Remediated

WON treats security as a **layered, compiler-verified architecture** spanning compile-time memory safety, static capability auditing, hardware-isolated secret storage, immutable memory pages, and kernel-enforced syscall/filesystem lockdown.

<div class="won-diagram-frame">
  <img src="../assets/won-silicon-seal.svg" alt="WON Silicon and Kernel Seal Defense-in-Depth Architecture" />
</div>

---

## 1. WON Silicon + Kernel Seal (`std::security::seal` & `--seal-caps`)

Introduced in `v4.6.0`, **Silicon + Kernel Seal** delivers OpenBSD `pledge`/`unveil`-class isolation directly in the WON compiler and standard library — callable with **zero `unsafe`** blocks.

### Layer 1: Compiler-Driven Capability Sealing (`--seal-caps`)

Passing `--seal-caps` to `wonc build` translates the program's statically audited capabilities (or explicit `--allow-caps=...` manifest) into a startup `seccomp-bpf` lockdown emitted directly into the compiled binary on both **KATS Native** and **`--backend-c`**:

```bash
wonc build --seal-caps -o /tmp/signer signer.won
wonc audit --allow-caps=fs_read,crypto signer.won
```

### Layer 2: Hardware-Isolated `SecretVault`

`SecretVault` protects cryptographic keys, API tokens, and signing secrets in RAM against out-of-bounds reads, Heartbleed-style disclosures, swap leaks, and core-dump exfiltration:

- **Memory pinning & anti-dump**: Allocates page-aligned memory pinned with `mlock()` and excluded from core dumps with `MADV_DONTDUMP`.
- **Intel MPK/PKU (`WRPKRU`)**: On PKU-capable CPUs, enforces per-thread hardware protection keys at **~25.5 ns/op** — inaccessible even to other threads in the same process.
- **`PROT_NONE` fallback**: On non-PKU CPUs (including ARM64 and macOS), falls back to spinlock-serialized `mprotect(PROT_NONE)` guards around each brief copy window. Use `seal::require(seal::cap_pku())` when hardware per-thread isolation is mandatory.
- **Zero-`unsafe` API**: `vault_new`, `vault_write_str`, `vault_write_string`, `vault_read_string`, and `vault_destroy` (zeroizes memory before unmapping).

### Layer 3: Immutable Pages (`seal::mseal_ro`)

On Linux 6.10+, `seal::mseal_ro(ptr, len)` permanently seals read-only memory pages via the kernel `mseal()` syscall, causing any future `mprotect(RW)`, `munmap()`, or `mremap()` attempt to fail with `EPERM`.

### Layer 4: Granular `seccomp-bpf` & Landlock LSM Profiles

Rather than an all-or-nothing sandbox, `std::security::seal` provides composable lockdown profiles and allow-lists:

| Function | Guarantee |
|---|---|
| `seal::lockdown_compute_only()` | Irreversibly blocks `execve`, `socket`, `openat`, `ptrace`, and `W+X` `mmap` |
| `seal::lockdown_network_server()` | Blocks `execve`, `ptrace`, and `W+X` `mmap` while allowing socket I/O |
| `seal::lockdown_cli_tool()` | Blocks `socket`, `ptrace`, and `W+X` `mmap` while allowing local file I/O |
| `seal::landlock_allow_dir(path, flags)` | Restricts filesystem access to explicitly allow-listed directories (Landlock LSM) |
| `seal::landlock_allow_tcp_port(port, flags)` | Restricts TCP bind/connect operations to allow-listed ports |
| `seal::status()` / `seal::require(mask)` | Probes active hardware/kernel capabilities (`has_pku`, `has_mseal`, `has_seccomp`, `has_landlock`, `landlock_abi`) and fails closed (`seal::require_or_abort`) |

### Complete Zero-`unsafe` Sealed Signer Example

```python
import std::crypto::sha256
import std::security::seal
import std::strings::string

fn main() -> i32:
    var vault = seal::vault_new(4096 as u64)
    let _ = seal::vault_write_str(&vault, 0 as u64, "signing-key-2026")

    // Irreversibly lock down syscalls before touching the secret
    let _ = seal::lockdown_compute_only()

    var key = seal::vault_read_string(&vault, 0 as u64, 16 as u64)
    var msg = string::string_from("authorize:tx:9981")
    var mac = sha256::hmac_sha256_string(&key, &msg)
    mac.println()

    mac.release()
    msg.release()
    key.release()
    seal::vault_destroy(&mut vault)
    return 0
```

Verify hardware and kernel enforcement on your host:

```bash
bash tools/test_silicon_seal.sh
```

---

## 2. Compile-Time Ownership, Capabilities & `unsafe:` Isolation

1. **Affine Ownership & NLL Borrow Checking**: Prevents use-after-move (`WON-MEM-001`), double-free, and overlapping mutable borrows (`WON-MEM-004`) at compile time with deterministic `Drop` elaboration and zero garbage collector.
2. **Static Capability Tracking**: `wonc audit` traverses the full call graph (including aliases and path calls) to report `cap::fs_read`, `cap::fs_write`, `cap::net_connect`, `cap::net_listen`, `cap::env_read`, `cap::exec`, and `cap::unsafe_ffi`.
3. **Explicit `unsafe:` Boundaries**: Raw pointer arithmetic, unchecked casts, and `#import <header.h>` C FFI calls are rejected outside `unsafe:` blocks. All 55 core `std/` modules encapsulate any low-level syscalls behind zero-`unsafe` safe APIs.
4. **Hardened C11 / Sanitizer Verification**: Internal `--backend-c --hardened` builds apply `-fstack-protector-strong`, `-fcf-protection`, `-D_FORTIFY_SOURCE=3`, and `-fPIE -pie`, while CI continuously verifies ASan, LSan, UBSan, and TSan (0 data races).

---

## 3. Comprehensive Audit Hardening (63/63 Remediated)

All **63** compiler, backend, runtime, and supply-chain audit findings (20 Critical, 29 High, 13 Medium, 1 Low) are permanently remediated and regression-tested in `tools/verify_all.sh`:

- **Toolchain & Supply Chain**: Per-user `0700` `O_NOFOLLOW` 64-char SHA-256 build caches; trusted `WON_HOME` / executable-relative root resolution; `@response-file` and NUL-byte argument blocking; hardened `install.sh` with HTTPS & checksum verification; SHA-pinned GitHub Actions workflows.
- **KATS Native Backend Soundness**: Signed loop-bound validation in 64-byte SIMD auto-vectorization; pure single-parameter gating for LUT recursion specialization; `v128` spill/reload and `paddq` register preservation; `INT64_MIN / -1` and division-by-zero trap guards on both `x86_64` and `aarch64`; Darwin AAPCS64 variadic ABI parity; continuous 30-program KATS-vs-C11 differential fuzzing.
- **Runtime & Standard Library Safety**: Allocation overflow guards (`> PTRDIFF_MAX`), `O_NOFOLLOW | O_CLOEXEC` + `fchmod()` path hardening, `EINTR` retry loops, `MSG_NOSIGNAL`/`SO_NOSIGPIPE` TCP hardening, HTTP header injection/smuggling prevention, and permanent ASan/UBSan C runtime test coverage (`tests/runtime/test_won_rt.c`).
- **Frontend & Typechecker**: Strict `as` cast enforcement, recursive `&mut` place mutability checks, conditional `Copy` rules for `Option[T]`/`Result[T, E]`, 256-level parser recursion depth cap, and `Content-Length` / workspace-root confinement in `won lsp`.
