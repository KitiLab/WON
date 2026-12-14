# Phase 6 Acceptance Report — Embedded Python Integration

> **Status**: `IMPLEMENTED`
> **Date**: 2026-12-14
> **Compiler Version**: `1.0.0-selfhosted` (Edition `2026`, 100% Go-Free)

## 1. Deliverables & Verification Summary

| Deliverable | Implementation | Verification |
|---|---|---|
| Zero-IPC CPython C-API Runtime | [`std/runtime/won_py_rt.h`](../../std/runtime/won_py_rt.h) | Strict `-std=c11 -Wall -Wextra -Werror` clean under Clang & GCC in both portable in-process `dlopen` mode and direct `-DWON_EMBED_PYTHON_DIRECT` (`#include <Python.h>`) mode |
| Safe WON Standard Library Wrapper | [`std/python/cpython.won`](../../std/python/cpython.won) | Exposes `init`, `is_initialized`, `finalize`, `run`, `eval_i64`, `eval_f64`, `bind_i64`, `bind_f64`, `bind_str`, `roundtrip_i64`, `roundtrip_f64`, `bind_i64buf_zerocopy`, `has_module` |
| Multi-Header Module Loader Support | [`compiler/wonc/modules/loader.won`](../../compiler/wonc/modules/loader.won) | Deduplicates distinct `#import <...>` headers across modules (`<won_rt.h>` + `<won_py_rt.h>`) |
| Zero-Copy Buffer Protocol | `PyMemoryView_FromMemory` in `won_py_rt.h` | Directly exposes WON `vec::I64Buf` / raw `f64` buffers to embedded CPython (`memoryview.cast('q')` / `np.frombuffer`) with zero serialization or copy overhead |
| Golden Test Suite | [`tests/golden/phase6_python/test_phase6_python.won`](../../tests/golden/phase6_python/test_phase6_python.won) | 13/13 assertions PASS in both native and ASan+UBSan modes (`tools/run_golden_tests.py`) |
| End-to-End Example | [`examples/phase6_embedded_python/main.won`](../../examples/phase6_embedded_python/main.won) | Verified in Gate 8 of `tools/verify_all.sh` (both native `dlopen` and `-DWON_EMBED_PYTHON_DIRECT` `<Python.h>` direct compilation) |

## 2. Two Compilation Modes (Zero IPC in Both)

1. **Zero-Config In-Process Mode (Default)**:
   - `wonc build main.won` compiles with zero extra flags.
   - At runtime, `won_py_init()` loads the host `libpython3` (`WON_LIBPYTHON` env override or standard Linux/macOS framework/shared-library paths) in-process via `dlopen(RTLD_NOW | RTLD_GLOBAL)` and invokes CPython C-API symbols directly with zero IPC.
2. **Direct `<Python.h>` Mode (`-DWON_EMBED_PYTHON_DIRECT`)**:
   - Directly `#include <Python.h>` and links against `-lpython3.x` for environments requiring compile-time CPython header binding.

## 3. Scope Notes
- Zero-copy buffer exposure via `PyMemoryView_FromMemory` is `IMPLEMENTED` and directly compatible with NumPy (`np.frombuffer(won_buf, dtype=np.int64)`) and PyTorch (`torch.frombuffer`) whenever those packages are installed in the host Python environment.
- High-level typed wrapper crates for PyTorch/NumPy tensor shapes remain `PLANNED` for Phase 7 ecosystem packages.
