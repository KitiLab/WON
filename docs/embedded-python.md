# Embedded Python and Interop

WON can embed CPython directly inside a native binary through `std::python::cpython`, allowing in-process execution and direct buffer sharing via CPython's `PyMemoryView` protocol without IPC or serialization.

## Embedding CPython (`std::python::cpython`)

The example below initializes CPython, exposes a WON `I64Buf` as a writable `memoryview`, mutates the elements in place from Python, and reads the result back in WON:

```python
import std::collections::vec
import std::python::cpython

fn main() -> i32:
    if cpython::init() == false:
        return 1

    var tensor = vec::i64buf_new()
    vec::i64buf_push(&mut tensor, 10 as i64)
    vec::i64buf_push(&mut tensor, 20 as i64)
    vec::i64buf_push(&mut tensor, 30 as i64)

    let _b = cpython::bind_i64buf_zerocopy("won_tensor", &mut tensor, true)
    let _r = cpython::run("v = won_tensor.cast('q')\nfor i in range(len(v)): v[i] *= 2\n")
    let total = cpython::eval_i64("sum(v)", 0 as i64)
    println(f"sum={total}")

    let _c = cpython::run("del v, won_tensor")
    let _f = cpython::finalize()
    vec::i64buf_free(&mut tensor)
    return 0
```

### Lifetime Rules for `PyMemoryView`

`bind_i64buf_zerocopy` exposes a raw pointer into the WON `I64Buf` allocation. Always delete or release all Python references (`del v, won_tensor`) and finalize CPython **before** calling `vec::i64buf_free(&mut tensor)` or reallocating the buffer.

## Linking Modes

WON supports two ways of binding `libpython`:

1. **Dynamic discovery (`dlopen`, default)**: Loads `libpython3.x` at runtime with no compile-time Python header dependency.
2. **Direct `<Python.h>` linking**: Compile with `-DWON_EMBED_PYTHON_DIRECT` and link against your system `libpython` for direct C-API calls.

## Arrow and DLPack Adapters

- `std::python::arrow` provides an Apache Arrow C Data Interface (`ArrowArray` / `ArrowSchema`) adapter for exchanging columnar buffers with PyArrow, Polars, or DuckDB.
- `std::python::dlpack` provides a DLPack tensor adapter (`DLManagedTensor`) for exchanging dense arrays with PyTorch, JAX, or NumPy.

Both `std::python::arrow` (`export_i64buf_view`) and `std::python::dlpack` (`export_i64_1d_view`, `export_f32_1d_view`, `export_f64_1d_view` using DLPack v1.0 `DLManagedTensorVersioned`) support **true zero-copy view exports** with zero `malloc`/`memcpy`, as well as copy-owned exports when independent lifetimes are required.

## Related Pages

- [Standard Library Reference](stdlib.md)
- [C Interop & Unsafe](language-spec/c-interop-and-unsafe.md)
- [Polyglot & C FFI Bridges](interoperability.md)
