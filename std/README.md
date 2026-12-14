# WON v1.0.0 Standard Library (`std/`)

- **Status**: `IMPLEMENTED` (`v1.0.0`, Edition `2026`, Go-Free Self-Hosted)

## Modules

- `std/core/`: `memory.won` (low-level allocation/memory helpers), `math.won` (integer min/max/clamp/abs/gcd/pow/popcount)
- `std/io/`: `files.won` (file read/write/exists/mkdir_p), `stdio.won` (stdout write helpers)
- `std/collections/`: `vec.won` (`ByteBuf`, `I64Buf`), `hashmap.won` (`HashMapI64`)
- `std/sync/`: `sync.won` (Zero-GIL `pthread` `Scope`, `AtomicI64`, `MutexI64`, bounded `ChanI64`)
- `std/net/`: `tcp.won` (loopback POSIX TCP listener & client)
- `std/python/`: `cpython.won` (Phase 6 zero-IPC embedded CPython C-API & `PyMemoryView` zero-copy buffer protocol)
- `std/path/`: `path.won` (path join/basename/extension helpers)
- `std/env/`: `env.won` (`get`, `cwd`)
- `std/process/`: `process.won` (`run_exec`)
- `std/strings/`: `utf8.won` (UTF-8 validation, byte comparison, FNV-1a 64-bit hash)
- `std/json/`: `json.won` (JSON token & escape helpers)
- `std/security/`: `sandbox.won` (OS process hardening `restrict_no_new_privs`, `harden_process`, `is_hardened`, `backend_name`)
- `std/test/`: `assert.won` (test assertion helpers)
- `std/runtime/`: `won_rt.h` (portable C11/POSIX runtime header for Linux & macOS), `won_py_rt.h` (CPython C-API embedding header)
