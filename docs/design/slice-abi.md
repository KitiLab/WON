# Slice ABI Design – Owner Approved

> **Status**: `IMPLEMENTED` (Phase 2C.3.0 — read-only borrowed dynamic slices; D2.2 ratified in [OWNER-APPROVAL-SLICE-D2.2-2026-12-07.md](../decisions/OWNER-APPROVAL-SLICE-D2.2-2026-12-07.md))
> **Scope**: Read-only borrowed dynamic slices `&[T]` only. Mutable slices, owning
> dynamic arrays, slice allocation and slice FFI remain fail-closed (`WON-GEN-002`).

## D1 – Slice Representation

Read‑only borrowed slice (`&[T]`) is represented at runtime as a *fat pointer* consisting of:

```c
struct {
    const T *ptr;   // pointer to the first element (may be NULL for empty slice)
    size_t   len;   // number of elements in the slice
};
```

No `capacity` field, no ownership metadata. The slice is a pure view on existing storage; its lifetime is governed by the borrow checker.

The WON type `&[T]` is represented in TIR as `TypeRef { IsMut: false, Elem: TypeSlice(T) }`
and is lowered in the C11 backend to the 16‑byte fat descriptor above — exactly mirroring the
established `&str` → `_won_str_t { const uint8_t* ptr; size_t len; }` convention.

## D2 – Empty Slice

Empty slice is the canonical `{NULL, 0}`. No global sentinel variable, no heap allocation.

**Canonical form applies to every empty slice, however it was produced.** An empty *sub-range*
view (`s[a..b]` with `a == b`, or `s[a..=a-1]`-shaped ranges) is an empty slice and must therefore
be `{NULL, 0}` as well — never a non-NULL pointer paired with a zero length. The emptiness
decision is made on the **validated result length** of the sub-range, not on the length of the
source slice:

1. The range is fully validated against the source slice length first.
2. Only then is the result length computed from the validated bounds.
3. A zero result length yields `.ptr = NULL` and `.len = 0`, with **no pointer arithmetic
   performed at all**.
4. A nonzero result length yields the source backing pointer offset by the validated start
   index.

**Indexing & range rules**
- **Compile‑time rejection**: when the compiler can prove statically that an index or range is out of bounds, the program must be rejected at compile time.
- **Runtime bounds checking**: for dynamically‑determined indices or ranges, the generated code must perform a bounds check before any pointer arithmetic.
- **NULL handling**: no pointer arithmetic or dereferencing is performed on a NULL pointer; empty slices are never dereferenced.
- **Iteration**: an empty slice yields zero iterations; loop bodies are not executed.
- **Validation order**: bounds validation precedes any pointer arithmetic.

### D2.2 – Zero‑Sized Element Types

A slice whose element type is zero‑sized (`unit`, an all‑zero‑sized struct or tuple, or an array
of zero‑sized elements) has **no physical element storage**: the backing array is represented by
the established zero‑sized dummy layout and carries only a logical length. Consequently:

- The slice view's data pointer is **always `NULL`**, while its length is the true logical
  element count. The view therefore describes a non‑empty *logical* slice with no storage.
- The backend never dereferences that pointer and never performs pointer arithmetic on it.
  Element access degrades to the established zero‑sized dummy value, exactly as zero‑sized
  fixed‑array element access does.
- Bounds validation is preserved for zero‑sized element slices: the index is still checked
  against the runtime slice length, so an out‑of‑bounds index still fails through the
  established runtime mechanism rather than being silently accepted.
- Sub‑range views of a zero‑sized element slice keep the same `NULL` data pointer and carry the
  validated result length.

This introduces no new ABI: the slice remains the D1 `{const T* ptr; size_t len;}` descriptor;
only the value of the `ptr` field is fixed for the case where `T` has no storage.

### D2.1 — Runtime bounds failure vs. `WON-GEN-002` (mandatory distinction)

`WON-GEN-002` is a **compile‑time** diagnostic meaning "this construct is not implemented by the
C11 backend". It is **not** a runtime bounds‑check failure and must never be used for one.

Runtime bounds failures reuse the **established** runtime mechanism already used for
fixed‑array dynamic indexing:

```c
static inline size_t _won_chk_idx_s(int64_t idx, size_t len) {
    if (idx < 0 || ((uint64_t)idx) >= ((uint64_t)len)) {
        fprintf(stderr, "WON index out of bounds\n");
        abort();
    }
    ...
}
```

Slice range validation uses the same convention in the same runtime helper family
(`_won_chk_slice_range`, `fprintf` + `abort`). No new panic or trap framework is introduced.

Summary:

| Situation | Mechanism | Observable result |
|---|---|---|
| Construct not implemented by the C11 backend | `WON-GEN-002` (compile-time) | `wonc build` fails before any C file is written |
| Statically provable out-of-bounds index/range | `WON-TYP-008` (compile-time) | `wonc check` / `wonc build` fails |
| Dynamically out-of-bounds index/range | `_won_chk_idx_s` / `_won_chk_slice_range` (runtime) | `WON index out of bounds` on stderr, `abort()`, non-zero exit status |

## D3 – C Typedef Naming

For each concrete element type a deterministic typedef is emitted, e.g.:

```c
typedef struct { const u8 *ptr; size_t len; } _won_slc_26_t; // 26 = TIR type ID of &[u8]
```

The name `_won_slc_<type-id>_t` is stable within a compilation unit and avoids collisions. The public ABI is not promised; this naming is internal to the C11 backend. A `_Static_assert` pins the size (16 bytes) and alignment (pointer alignment) of every emitted slice descriptor.

## D4 – Source Syntax

* `arr.as_slice()` – explicit conversion from a fixed‑size array to a borrowed slice.
* `&arr` – retains ordinary reference semantics (`&[N]T`). No implicit coercion except where the existing type system already permits unsized coercion from array to slice; that path is kept but validated with borrow provenance.
* No `&mut [T]` support.

The unsize coercion `&[T; N] -> &[T]` is permitted **only** where the existing type system already
supports it (`CanAssign` / `CommonType` / argument-or-return compatibility), and is realised as an
explicit borrow followed by a view construction — never as an implicit conversion that bypasses
ownership checking.

## D5 – Reuse Existing TIR

The existing TIR operations are reused unchanged wherever their semantics are already correct:

| Operation | TIR form used |
|---|---|
| Slice length (`s.len()`) | `OpBuiltinCall` with `BuiltinLen` (same builtin as `&str` / `[T; N]`) |
| Slice view construction (`arr.as_slice()`, `arr[a..b]`, `s[a..b]`) | `OpExtract` with `ProjSubslice` |
| Slice element access (`s[i]`) | `OpExtract` with `ProjDynIndex` / `ProjConstIndex` |
| Slice iteration (`for x in s`) | explicit induction-variable lowering to a boolean branch (`TermBranchIf`) |

The only new frontend operation is `BuiltinAsSlice` semantics carried by the CFG compute op
`CompSliceView`, which produces a value of type `&[T]`. It does **not** duplicate `ProjDynIndex`,
`ProjSubslice` or `BuiltinLen`.

Iteration is deliberately *not* expressed through `SwitchLoopIter`: the multi‑way switch
terminator remains fail-closed in the C11 backend, so slice iteration is lowered to an explicit
index loop whose trip count is the runtime slice length.

## D6 – Fail‑Closed Behavior

Any operation not fully supported (e.g., mutable slices, capacity queries, or slice creation from unsupported sources) will emit `WON-GEN-002` diagnostics and remain gated.

Explicitly gated in Phase 2C.3.0:

* `&mut [T]` (mutable slice views) — `WON-GEN-002`.
* `.capacity()` on slices — `WON-GEN-002` (no capacity field exists).
* Slice creation from aggregates other than fixed-size arrays — `WON-GEN-002`.
* Slice-typed FFI parameters and returns — `WON-GEN-002`.
* Slice comparison (`==`, `!=`) — `WON-GEN-002`.
* Range-expression iteration (`for i in 0..10`) — remains `WON-GEN-002` (multi-way switch).

A capability restriction is removed only when the exact feature passes frontend, TIR
verification, backend generation **and** native execution tests.

---
*All source comments remain in Simplified Chinese; this design document is English for stakeholder review.*
