# WON Windows Sandbox Architecture (`std::security::sandbox`)

> **Status**: `SPECIFIED` (`v1.5`)
> **Target**: `windows-x86_64` / `windows-aarch64`
> **Sibling Backends**: Linux Landlock + seccomp-bpf (`IMPLEMENTED`), macOS Seatbelt (`IMPLEMENTED`)

## 1. Objective

Provide parity on Windows for WON's capability-enforced OS sandbox (`std::security::sandbox::apply_profile`), ensuring untrusted WON binaries and sandboxed AI tool runners can restrict filesystem, network, process spawning, and resource usage with zero external runtime dependencies.

## 2. Capability-to-OS-Primitive Mapping

| WON Capability / Profile | Linux (`IMPLEMENTED`) | macOS (`IMPLEMENTED`) | Windows (`SPECIFIED`) |
|---|---|---|---|
| **Filesystem read/write allowlist** | Landlock ABI v1+ ruleset | Seatbelt `(deny file-write*)` + subpath allowlist | **AppContainer** SID + explicit `SetNamedSecurityInfoW` ACLs on allowed directories |
| **Network denial (`!net`)** | seccomp-bpf (`socket`/`connect` EPERM) | Seatbelt `(deny network*)` | AppContainer without `INTERNET_CLIENT` / `PRIVATE_NETWORK_CLIENT_SERVER` capabilities |
| **Process spawn denial (`!proc`)** | seccomp-bpf (`fork`/`clone`/`execve`) | Seatbelt `(deny process-exec*)` | **Job Object** (`JOB_OBJECT_LIMIT_ACTIVE_PROCESS = 1`) + `JOB_OBJECT_UILIMIT_ALL` |
| **Memory & CPU ceiling** | `setrlimit(RLIMIT_AS/CPU)` | `setrlimit(RLIMIT_AS/CPU)` | **Job Object** `JOBOBJECT_EXTENDED_LIMIT_INFORMATION` (`ProcessMemoryLimit`, `PerJobUserTimeLimit`) |
| **Privilege drop** | `PR_SET_NO_NEW_PRIVS` | Seatbelt non-escalating profile | **Restricted Token** (`CreateRestrictedToken` with `DISABLE_MAX_PRIVILEGE` + `LUA_TOKEN`) |

## 3. Runtime Entry Point Contract (`std/runtime/won_rt.h`)

`won_rt_sandbox_apply(uint64_t flags)` will return:
- `0` on `posix-rlimit` / restricted-token fallback
- `1` when Linux Landlock / macOS Seatbelt / Windows AppContainer+JobObject enforcement is active
- `< 0` on hard enforcement failure when `--hardened` strict mode is requested.

## 4. Rollout Plan

1. **v1.5 (`CURRENT`)**: Architectural specification, CI Windows toolchain smoke job, and capability contract alignment.
2. **v2.0+**: Native Win32 `CreateJobObjectW` + `AssignProcessToJobObject` + `CreateRestrictedToken` implementation in `std/runtime/won_rt.h` verified on `windows-latest` CI runners.
