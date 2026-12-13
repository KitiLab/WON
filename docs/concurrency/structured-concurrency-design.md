# Phase 3 Structured Concurrency & Zero-GIL Runtime

Date: 2026-12-13  
Governing ADR: [ADR-008](../decisions/ADR-008-structured-concurrency-and-zero-gil.md)  
Status: `IMPLEMENTED` (Verified in `std/runtime/won_rt.h`, `std/sync/sync.won`, `tests/golden/phase3_concurrency`, and `examples/phase3_concurrent_server/main.won` under native, ASan+UBSan, and strict Clang).

## 1. Core Guarantees (Preserving ADR-008)

1. **No Global Interpreter Lock (Zero-GIL)**: Concurrent tasks execute across native OS worker threads (`pthread_create`/`pthread_join`, linked via `-pthread` on both Linux and macOS) without a global runtime lock.
2. **Structured Lifetimes (`sync::Scope`)**: Child worker tasks registered in a `Scope` (`won_rt_scope_spawn`) are deterministically joined and reclaimed by `sync::scope_join_all` before scope exit — zero detached threads and zero ASan leaks.
3. **Thread-Safe Synchronization Primitives (`std/sync/sync.won`)**:
   - `AtomicI64`: C11 `<stdatomic.h>` lock-free atomic load/store/fetch_add.
   - `MutexI64`: POSIX `pthread_mutex_t` mutual exclusion guard.
   - `ChannelI64`: Bounded mutex + condition-variable FIFO ring buffer with clean `chan_close` broadcast wakeups.
4. **Static Race Rejection**: Invalid unsynchronized captures inside `scope` continue to fail closed with `WON-SEM-010` (`tests/language-spec/invalid/concurrency/race_condition_capture.won`).

## 2. Networking Integration

- Multi-threaded TCP servers combine `std::sync::sync` (`Scope` OS workers) with `std::net::tcp` (POSIX sockets), verified end-to-end in `tests/golden/phase3_stdlib` and `examples/phase3_concurrent_server/main.won`.
- Work-stealing Chase-Lev deques and `kqueue`/`epoll` async reactors remain `PLANNED` for Phase 4 high-concurrency scaling.
