# WON Phase 2C.3.0 — Dynamic Slices, Borrowed Views & Native Iteration

> **Document Status**: `IMPLEMENTED`
> **Milestone**: Phase 2C.3.0 — Read-only borrowed dynamic slices (`&[T]`)
> **Verification Hardening**: Phase 2C.3.0.1 — see [§5.2 Verification Design](#52-verification-design)
> **Correctness Closure**: Phase 2C.3.0.2 — canonical empty sub-slices and zero-sized element safety (see [§6](#6-phase-2c3-02-canonical-empty-slices-and-zero-sized-element-safety))
> **Target ABI**: `x86_64-redhat-linux-gnu` (Linux x86_64 LP64, ISO C11 `-std=c11 -pedantic-errors -Wall -Wextra -Werror`)
> **Design Source of Truth**: [`docs/design/slice-abi.md`](../design/slice-abi.md) (owner-approved D1–D6)

---

## 1. Scope

Phase 2C.3.0 implements a correct, useful subset of **read-only borrowed dynamic slices**:

- Slice creation from fixed-size arrays (`arr.as_slice()`).
- Pointer-plus-length representation (`{ const T* ptr; size_t len; }`).
- Length inspection (`s.len()`, `s.is_empty()`).
- Bounds-safe indexing (`s[i]`).
- Subslicing / range operations (`s[a..b]`, `s[a..=b]`).
- Iteration (`for x in s`, `for x in arr`).
- Correct borrow validation through the existing CFG ownership/borrow analyzer.

Slices are **borrowed views**. They never allocate, never release backing storage, and never
take ownership of the elements they observe.

Explicitly **out of scope** (remain fail-closed, `WON-GEN-002`):
`&mut [T]`, owning dynamic arrays / `Vec`, slice resizing, generic instantiation,
user-defined iterator traits, slice-typed FFI, `@repr(C)`/`@repr(packed)`, new panic
frameworks, cross-platform or alternative backends.

---

## 2. Capability Matrix

| Construct | Status | Notes |
|---|---|---|
| `arr.as_slice()` on `[T; N]` | **Fully supported** | Zero-copy shared borrow; no element copy, no allocation |
| `&arr` unsize coercion to `&[T]` | **Fully supported** | Contextual only (`let s: &[T] = &arr`); realised as borrow + view construction |
| `&[T]` representation | **Fully supported** | 16-byte fat pointer `{ const T* ptr; size_t len; }`, `_Static_assert`-pinned |
| `s.len()` / `s.is_empty()` | **Fully supported** | Length read from the runtime descriptor, never from a static constant |
| `s[i]` (literal index) | **Fully supported** | Compile-time rejection when the source length is statically known and the index is provably out of range |
| `s[i]` (dynamic index) | **Fully supported** | Runtime bounds check against the runtime slice length before any pointer arithmetic |
| `s[a..b]`, `s[a..=b]` | **Fully supported** | Runtime range validation (start ≤ end ≤ len) before any pointer arithmetic |
| `arr[a..b]` | **Fully supported** | Subslice directly on a fixed-size array |
| `for x in s` / `for x in arr` | **Fully supported** | Explicit induction variable; trip count = runtime length; empty slice ⇒ zero iterations |
| `break` / `continue` inside slice iteration | **Fully supported** | `continue` targets the induction-variable increment block |
| Empty slice (`s[1..1]`, zero-length source) | **Fully supported** | Canonical representation `{ NULL, 0 }` — decided from the validated result length, never from the source length; never dereferenced, never pointer-arithmetic'd |
| Zero-sized element slice (`[Empty; N].as_slice()`) | **Fully supported** | Data pointer always `NULL` (no physical storage); logical length preserved; element access yields the established zero-sized dummy; bounds validation retained |
| `&mut [T]` | **Not implemented** | `WON-GEN-002` |
| Slice as function parameter / return value | **Not implemented** | `WON-GEN-002` (ownership analysis rejects escaping slices with `WON-MEM-003` first) |
| Slice across the C FFI boundary | **Not implemented** | `WON-GEN-002`; byte ranges must cross via `.as_ptr()` |
| `s == t` (slice comparison) | **Not implemented** | `WON-GEN-002` |
| `s.capacity()` | **Not implemented** | `WON-GEN-002` (no capacity field exists in the ABI) |
| Slice creation from non-array aggregates | **Not implemented** | `WON-GEN-002` |
| Range-expression iteration (`for i in 0..10`) | **Not implemented** | `WON-GEN-002` (multi-way switch terminator remains gated) |
| Direct fixed-array indexing `arr[i]` | **Not implemented** | Remains `WON-GEN-002` — existing fixed-array indexing semantics are preserved unchanged; use `arr.as_slice()[i]` |

---

## 3. Architecture

### 3.1 Frontend (`internal/checker`, `internal/types`)

- `resolveBuiltinMethodSig` gains the `as_slice` builtin method: a fixed-size array receiver
  `[T; N]` yields the read-only slice view type `&[T]` with the concrete element type `T`
  ([`expressions.go`](../../compiler/poc/internal/checker/expressions.go)).
- `checkBorrowExpr` performs the unsize coercion `&[T; N] -> &[T]` **only** when the
  contextual expected type is a read-only slice view and the element types match.
- `types.Context.CanAssign` and `types.Context.CommonType` learn the same
  `&[T; N] -> &[T]` unsize relation so that arguments and returns agree with the
  contextual coercion ([`relations.go`](../../compiler/poc/internal/types/relations.go)).
- `internal/checker/slice_static.go` implements the **static slice length analysis**:
  lengths that are determinable at compile time (an `as_slice()` over a fixed-size array,
  or a subslice with literal bounds) are recorded per expression and per local binding.
  A literal index or literal range that is provably out of range is rejected at compile
  time with **`WON-TYP-008`**.
- `internal/checker/backend_caps.go` keeps the backend capability contract fail-closed:
  slice views are permitted in local and expression positions only; slice-typed function
  parameters/returns, mutable slices and range-expression iteration stay gated.

### 3.2 Ownership & Borrowing (`internal/cfg`, `internal/borrow`)

No parallel borrow checker is introduced. The slice's shared borrow is an ordinary
`OpBorrowShared` loan on the source place, so the existing CFG-based ownership analysis
applies unchanged:

- A slice that would outlive its owner is rejected with **`WON-MEM-003`**
  (local reference escape).
- A mutable borrow conflicting with a live slice borrow is rejected with **`WON-MEM-004`**
  (borrow exclusivity conflict).
- Non-lexical lifetimes end the loan at the slice's last use, so a later `&mut` borrow of
  the same array is accepted.

### 3.3 TIR (`internal/tir`)

| Operation | TIR form |
|---|---|
| Slice view construction | `OpExtract` with `Projection{Kind: ProjSubslice}` |
| Slice element access | `OpExtract` with `Projection{Kind: ProjDynIndex / ProjConstIndex}` |
| Slice length | `OpBuiltinCall` with `BuiltinKind: BuiltinLen` (the same builtin as `&str` and `[T; N]`) |

- `Projection` carries `RangeStartValue`, `RangeEndValue`, `HasRangeStart`, `HasRangeEnd`
  and `IsInclusive` for subslice bounds ([`place.go`](../../compiler/poc/internal/tir/place.go)).
- The TIR verifier enforces the slice invariants: the result of a slice view construction
  must be a read-only slice view `&[T]`; the base must be a shared borrow of a fixed-size
  array or of a read-only slice; the element types must agree; the index and range bound
  operands must be declared integer registers
  ([`verify.go`](../../compiler/poc/internal/tir/verify.go)).
- The TIR dump is deterministic and explicitly records the slice projections
  (`Extract %v[..]`, `Extract %v[%%n]`) ([`dump.go`](../../compiler/poc/internal/tir/dump.go)).

### 3.4 C11 Backend (`internal/codegen/c11`)

- **Layout**: a read-only slice view maps to a 16-byte fat descriptor
  `typedef struct { const T* ptr; size_t len; } _won_slc_<id>_t;` with a `_Static_assert`
  pinning size and alignment. The name is derived from the TIR type id, so it is stable
  within a compilation unit and collision-free
  ([`layout.go`](../../compiler/poc/internal/codegen/c11/layout.go),
  [`types.go`](../../compiler/poc/internal/codegen/c11/types.go)).
- **No sentinel**: an empty slice is the canonical `{ NULL, 0 }`. No global sentinel object
  is emitted for slices; the slice view never reuses the `String` empty sentinel.
- **View construction** ([`emitter.go`](../../compiler/poc/internal/codegen/c11/emitter.go)):
  - whole-array view → `{ .ptr = <array elems>, .len = N }`, with `ptr = NULL` when `N == 0`;
  - whole-slice view → `{ .ptr = <slice>.ptr, .len = <slice>.len }`;
  - subslice → range validation **first**, then pointer arithmetic, with the result length
    computed as `end - start (+ 1 for closed ranges)`.
- **Bounds checking**:
  - literal index → `_won_chk_idx_s(INT64_C(k), (slice).len)`;
  - dynamic index → `_won_chk_idx_s` / `_won_chk_idx_u` against the runtime slice length;
  - range → `_won_chk_slice_range(start, end, len, inclusive)`.
  These reuse the **existing** runtime bounds-check helpers already used for fixed-array
  indexing; no new panic or trap framework is introduced.
- **Iteration**: the C11 backend emits an explicit induction-variable loop whose trip count
  is the runtime slice length; `continue` jumps to the increment block so the induction
  variable always advances.

### 3.5 The `&[u8]` representation

`&[u8]` previously had a special thin-pointer representation (`const uint8_t*`) used only by
the Phase 0B `.as_bytes().as_ptr()` pattern, which silently discarded the byte count.
Phase 2C.3.0 unifies it with every other `&[T]`: it is now the same 16-byte fat descriptor.
Consequently:

- `.as_bytes()` on a `&str` preserves the byte count (`{ .ptr, .len }`), matching the
  documented Phase 2C.2 contract that `.as_bytes()` returns `&[u8]` over the exact
  `[ptr, ptr + len)` byte range.
- `.len()` on a `&[u8]` now returns the real length instead of a constant `0`.
- The Phase 0B `.as_bytes()` alias contract (the alias may only be consumed through
  `.as_ptr()`) is preserved by the checker and by the C11 capability validator.
- Byte ranges may only cross the C ABI boundary through an explicit `.as_ptr()` conversion.

---

## 4. Diagnostic Separation

| Situation | Diagnostic | Phase |
|---|---|---|
| Construct not implemented by the C11 backend | `WON-GEN-002` | Compile time |
| Statically provable out-of-bounds slice index / range | `WON-TYP-008` | Compile time |
| Slice escaping its owner | `WON-MEM-003` | Compile time |
| Conflicting mutable / shared borrow involving a live slice | `WON-MEM-004` | Compile time |
| Dynamically out-of-bounds slice index | `WON index out of bounds` + `abort()` | Runtime |
| Dynamically out-of-bounds slice range | `WON slice range out of bounds` + `abort()` | Runtime |

`WON-GEN-002` is **never** used for a runtime bounds failure, and runtime bounds failures
never report `WON-GEN-002`.

---

## 5. Verification Matrix

### 5.1 Evidence

| Area | Evidence |
|---|---|
| Frontend tests | `internal/checker/slice_test.go` — supported forms, rejected sources, static bounds rejection, ownership negatives and positives, range-iteration gating |
| TIR tests | `internal/tir/slice_test.go` — valid slice IR accepted, malformed IR rejected (result type, base mutability, element type mismatch, unsupported base kind, missing / non-integer index operand, non-integer range bounds), deterministic dump |
| Native execution | `internal/codegen/c11/slice_exec_test.go` — view creation, length, element access, subslice, nested subslice, empty view, empty iteration, iteration sum, break/continue, unsize coercion, borrow-view semantics, element-type preservation, inclusive ranges; exact stdout **and** exit status asserted under **both GCC and Clang** |
| Inclusive ranges | `internal/codegen/c11/slice_exec_test.go` — `s[0..=1]`, inclusive range ending at the final valid index, single-element inclusive range, nested inclusive range; exact resulting length and element values, under both GCC and Clang |
| Runtime bounds failure | `internal/codegen/c11/slice_exec_test.go` — dynamic index, dynamic range and dynamic **inclusive** range abort under both GCC and Clang; stderr is asserted to be **exactly** the established boundary-failure message, and the process wait status is inspected to require `SIGABRT` |
| Memory safety | `internal/codegen/c11/slice_sanitizer_test.go` — the same corpus is executed under **GCC ASan + UBSan** and **Clang ASan + UBSan** as two **independent** suites; neither may stand in for the other |
| Zero-copy view | `internal/codegen/c11/slice_zero_copy_test.go` — generated-C assertions (no allocator or copy call inside any slice-view initializer, no nested compound literal, the view must reference the array's own element storage) plus a runtime allocation-guard probe that proves the backing-storage pointer, the length and the element values are unchanged and that **no** allocator call occurs |
| Empty sub-slice canonicalization | `internal/codegen/c11/slice_empty_test.go` — `s[0..0]`, `s[1..1]`, `s[len..len]`, nested empty sub-slices and empty slices produced from already-empty slices; asserts length zero **and** pointer equality with the D2 canonical empty slice; generated-C assertions that emptiness is decided from the validated result length |
| Zero-sized element safety | `internal/codegen/c11/slice_zst_test.go` — zero-sized element array conversion, constant indexing, dynamic indexing, iteration, unsize coercion, zero-sized-array element slices, generated-C "no pointer access" assertions, preserved static bounds rejection (`WON-TYP-008`) |
| Deterministic slice fuzzing | `internal/codegen/c11/slice_zst_fuzz_test.go` — `TestSliceZSTDeterministicSeeds` (84 emitted, 0 rejected), `TestSliceEmptyCanonicalizationDeterministicSeeds` (84 emitted), `FuzzSliceZSTElementSafety` |
| CLI end-to-end | `tests/slice_cli_test.go` — `wonc check` / `wonc build` production path, exact stdout and exit status, fail-closed gating, compile-time vs runtime diagnostic separation |
| Fuzzing | `internal/codegen/c11/slice_fuzz_test.go` — `FuzzSliceViewAndBounds` (45 s, 308 291 executions, 0 crashes) plus 84 deterministic slice seeds |
| Regression suite | `go test ./...` in `compiler/poc` — all packages green |

### 5.2 Verification Design

**Exit status and signal termination.** A process terminated by `abort()` is reported by the
shell as the numeric status `128 + SIGABRT`, while Go's `ExitError.ExitCode()` reports `-1`.
Neither representation can be used to distinguish signal termination from an ordinary
non-zero exit, so every native execution in the slice suite parses the real process wait
status (`syscall.WaitStatus`) and asserts `Signaled()` plus `Signal() == SIGABRT` explicitly.
An unexpected non-zero exit is never silently accepted.

**Independent sanitizer suites.** GCC and Clang sanitizers run as two separate top-level
tests (`TestC11SliceSanitizerGCC`, `TestC11SliceSanitizerClang`). The previous design —
prefer GCC, fall back to Clang, and log a skip when neither is usable — is removed: a
Clang sanitizer pass can no longer stand in for a missing GCC sanitizer pass.

| Situation | Behaviour |
|---|---|
| Compiler and sanitizer runtime usable | The suite runs and every case must pass |
| Compiler or sanitizer runtime unavailable, local environment | The suite is **skipped** with an explicit message stating that the sanitizer verification was *not* performed for that compiler |
| Compiler or sanitizer runtime unavailable, required CI environment | The suite **fails** |

The required CI environment is selected by `WON_REQUIRE_SANITIZERS=1`. The CI job
`Bootstrap Compiler Tests` sets it, and additionally installs / verifies `gcc`, `clang` and
their sanitizer runtimes (`libasan`, `libubsan`) before running the suite, so that a
missing toolchain can never be mistaken for a passing sanitizer verification.

**Local environments with a relocated sanitizer runtime.** On some distributions the
compiler's `libasan.so` linker script embeds an absolute path that does not exist on the
machine, while the runtime itself is present. Setting `WON_SANITIZER_LIB_DIR` to a
directory holding corrected `libasan.so` / `libubsan.so` linker scripts adds that directory
to the sanitizer link search path and makes the GCC suite genuinely executable locally.
`LD_LIBRARY_PATH` must additionally point at the runtime libraries themselves.

---

## 6. Phase 2C.3.0.2 — Canonical Empty Slices and Zero-Sized Element Safety

Phase 2C.3.0.2 is a narrow correctness follow-up. It changes **no** slice semantics, **no**
supported capability and **no** fail-closed gate; it repairs two representation defects that
the Phase 2C.3.0 baseline left open.

### 6.1 Canonical empty sub-slice representation

The baseline chose the empty-slice data pointer from the **source** slice length:

```c
.ptr = (base_len == 0) ? NULL : (base_ptr + start)
```

Consequently an empty sub-range such as `s[1..1]` was emitted as a **non-NULL pointer paired
with a zero length** — not the D2 canonical `{NULL, 0}` — and the pointer arithmetic
`base_ptr + start` was executed even when the result was empty.

The corrected emission validates the range first, computes the validated result length, and
only then decides the representation:

```c
_won_chk_slice_range(_won_slc_start, _won_slc_end, base_len, inclusive);
size_t _won_slc_len = _won_slc_end - _won_slc_start + inclusive_adjust;
dest = (res_t){ .ptr = (_won_slc_len == 0) ? NULL : (base_ptr + _won_slc_start), .len = _won_slc_len };
```

Properties:

- Range validation always precedes any pointer arithmetic.
- The result length is computed only from validated bounds (the check guarantees
  `start <= end`, so the subtraction cannot underflow).
- A zero result length yields `{NULL, 0}` and performs **no** pointer arithmetic at all.
- A nonzero result length keeps the source backing pointer plus the validated start offset.
- Inclusive / exclusive semantics and the established runtime bounds-failure mechanism are
  unchanged.

### 6.2 Zero-sized element slice safety

A zero-sized element type (`unit`, an all-zero-sized struct or tuple, or an array of
zero-sized elements) has **no physical element storage**: the backing array uses the
established zero-sized dummy layout while still carrying a logical length. The baseline
therefore produced a slice view with a **non-zero length and a NULL data pointer**, and slice
indexing emitted direct pointer access — a NULL dereference.

The baseline defect was observable: at `-O0` the generated program terminated with `SIGSEGV`,
and under UBSan the run reported `runtime error: load of null pointer of type
'const struct _won_zst_t'`.

**Decision: Option A — correct zero-sized slice semantics are implemented.** The
representation can be made valid without undefined behaviour, so the feature is supported
rather than gated:

| Property | Behaviour |
|---|---|
| Data pointer | Always `NULL` — a zero-sized element type has no storage to address |
| Logical length | The true element count (`s.len()`), unaffected by the storage absence |
| Indexed value | The established zero-sized dummy, identical to zero-sized fixed-array element access |
| Iteration count | Equal to the runtime slice length |
| Pointer arithmetic | Never performed on the zero-sized slice pointer |
| Bounds validation | Preserved — the index is still checked against the runtime length |
| Allocation / ownership | None — the view remains a pure borrow |
| `as_ptr()` | Returns the slice's own pointer, which is `NULL` for a zero-sized element slice (the same result an empty slice already produces) |

No new public ABI is introduced: the slice remains the D1 `{const T* ptr; size_t len;}`
descriptor, and the `ptr` value for a storage-less element type follows directly from the D2.2
rule in [`docs/design/slice-abi.md`](../design/slice-abi.md).

Two **pre-existing** zero-sized *array* element-extraction defects were exposed by the same
investigation and were repaired in the same closure:

- Dynamic indexing of a zero-sized fixed array produced an unused index temporary, which
  failed the strict `-Werror` build.
- Iteration over a zero-sized fixed array is lowered through a slice view and therefore
  dereferenced the NULL pointer.

### 6.3 Capability impact

| Capability | Before | After |
|---|---|---|
| Empty sub-slice representation | Non-canonical (`non-NULL` pointer + zero length) | Canonical `{NULL, 0}` |
| `as_slice()` on a zero-sized element array | Emitted a NULL-dereferencing slice | Supported, NULL data pointer, no dereference |
| Zero-sized element slice indexing | NULL dereference (`SIGSEGV` / UBSan report) | Established zero-sized dummy value |
| Zero-sized element slice iteration | NULL dereference | Correct iteration count |
| Zero-sized fixed-array dynamic indexing | Strict-build failure (unused temporary) | Fixed |
| All other slice capabilities | — | Unchanged |
| All fail-closed gates | — | Unchanged |

### 6.4 Verification

| Area | Evidence |
|---|---|
| Empty sub-slice pointer canonicalization | `internal/codegen/c11/slice_empty_test.go` — `s[0..0]`, `s[1..1]`, `s[len..len]`, nested empty sub-slices, empty slices produced from already-empty slices; asserts length zero **and** pointer equality with the D2 canonical empty slice, and inequality with the source storage pointer |
| Generated-C canonicalization | `internal/codegen/c11/slice_empty_test.go` — every sub-range initializer must decide emptiness from the validated result length, must assign a NULL data pointer for the empty case, and the range check must precede the length computation |
| Zero-sized element slices | `internal/codegen/c11/slice_zst_test.go` — array conversion, constant indexing, dynamic indexing, iteration, unsize coercion, zero-sized-array element slices, generated-C "no pointer access" assertions, and preserved static bounds rejection (`WON-TYP-008`) |
| Deterministic fuzzing | `internal/codegen/c11/slice_zst_fuzz_test.go` — `TestSliceZSTDeterministicSeeds` (84 emitted, 0 rejected), `TestSliceEmptyCanonicalizationDeterministicSeeds` (84 emitted), `FuzzSliceZSTElementSafety` |
| Memory safety | The zero-sized slice and canonical empty sub-slice programs are part of the shared sanitizer corpus, so both GCC and Clang ASan/UBSan suites execute them |

---

## 7. Known Limitations

1. Slice-typed function parameters and return values are not supported; a slice that would
   escape its owner is rejected by the ownership analysis (`WON-MEM-003`) before the backend
   gate is reached.
2. Slice views cannot cross the C FFI boundary; use `.as_ptr()`.
3. Slice comparison (`==`, `!=`) is not implemented.
4. Direct fixed-array indexing (`arr[i]`) remains gated exactly as before this milestone;
   `arr.as_slice()[i]` is the supported route.
5. Range-expression iteration (`for i in 0..10`) remains gated.
6. The C11 typedef name `_won_slc_<type-id>_t` is an internal backend representation; no
   public C ABI stability is promised across compiler versions.
