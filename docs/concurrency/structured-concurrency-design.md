# Phase 3 Structured Concurrency & Zero-GIL Architecture Design

Date: 2026-12-08
Governing ADR: [ADR-008](../decisions/ADR-008-structured-concurrency-and-zero-gil.md)
Status: **PROPOSED (Owner Approval Required for Final `scope` Surface API)**

## 1. Core Guarantees (Preserving ADR-008)

1. **No Global Interpreter Lock (Zero-GIL)**: Concurrent tasks execute across OS worker threads without serialization on a single runtime lock.
2. **Structured Lifetimes**: Child tasks spawned inside a `scope s:` must reach terminal states (`Joined` or `Cancelled`) before `scope` exits.
3. **Send / Sync Static Enforcement**:
   - `Send`: Safe to transfer ownership across worker threads. Raw `*mut unit` handles and thread-affine FFI resources are `!Send` unless explicitly wrapped.
   - `Sync`: Safe to share `&T` across threads (`Mutex[T]`, `RwLock[T]`, immutable primitives). `&mut T` is never concurrently shared.
4. **Cooperative Cancellation & Failure Propagation**: Child task failures propagate via `Result` on `.join()`; cancellation flags are polled cooperatively at blocking/yield points.

## 2. Scheduler & I/O Separation

1. **Task Runtime**: Start with bounded OS thread pool (`pthread_create`) + per-worker deque for low complexity and measurable contention, before introducing work-stealing Chase-Lev deques under microbenchmark guidance.
2. **Nonblocking I/O Integration**: Target-native `kqueue` (macOS x86_64 & ARM64) and `epoll` (Linux x86_64) cleanly isolated behind `std/runtime/` adapters.
3. **Sync Primitives**: `Mutex[T]`, `RwLock[T]` with RAII guard drop, C11 `<stdatomic.h>` atomics, and bounded typed channels.
