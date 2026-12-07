# Phase 2C.4 — Slice Function APIs & Lifetime-Safe Composition

> **Document Status**: `APPROVED` (Owner Decisions D1–D6 Ratified 2026-12-07; Phase 2C.4.1 Authorized)  
> **Baseline HEAD**: `e2cd0aec450435fe8efdc2c4ff5b3322d1d0c9ec`  
> **Builds Upon**: `ADR-009` (TIR & C11 Backend), `ADR-011` (Ownership & Provenance), `ADR-012` (Native Layouts), [`slice-abi.md`](slice-abi.md) (D1–D6), [`OWNER-APPROVAL-SLICE-D2.2-2026-12-07.md`](../decisions/OWNER-APPROVAL-SLICE-D2.2-2026-12-07.md)  
> **Target ABI**: `x86_64-redhat-linux-gnu` (Linux x86_64 LP64, ISO C11 `-std=c11 -pedantic-errors -Wall -Wextra -Werror`)

---

## 1. Current Implementation Baseline

At `e2cd0aec450435fe8efdc2c4ff5b3322d1d0c9ec` (Phase 2C.3.0.3, verified in Linux CI `47814888524`), WON implements local-scope read-only borrowed dynamic slices (`&[T]`):

- **Implemented**: `arr.as_slice()`, contextual `&arr` unsize coercion (`let s: &[T] = &arr`), 16-byte fat descriptor `{ const T* ptr; size_t len; }`, `.len()`, `.is_empty()`, compile-time (`WON-TYP-008`) and runtime (`_won_chk_idx_s`, `_won_chk_slice_range`) bounds-checked indexing and subslicing (`s[a..b]`, `s[a..=b]`), `for x in s` / `for x in arr` with `break`/`continue`, canonical `{NULL, 0}` empty slices, and ratified D2.2 `{NULL, logical_length}` ZST element slices with fail-closed `sliceElementIsZST` error propagation.
- **Explicitly Gated (`WON-GEN-002`)**: Slice function parameters, slice function return values, `&mut [T]`, slice FFI, slice comparison (`==`, `!=`), `.capacity()`, range-expression iteration (`for i in 0..10`), and owning dynamic containers (`Vec`).

---

## 2. Relevant Existing Source Packages and Symbols

| Layer | File | Key Symbols | Current Role for Slices |
|---|---|---|---|
| Type System | `compiler/poc/internal/types/` | `Context.CanAssign`, `Context.CommonType`, `KindSlice` | Permits `&[T; N] -> &[T]` unsize coercion |
| Checker | `compiler/poc/internal/checker/expressions.go` | `checkBorrowExpr`, `checkCallExpr`, `checkCallArgs` | Checks call args via `CanAssign(argType, exp)` (`L1325`) |
| Checker | `compiler/poc/internal/checker/statements.go` | `checkReturnStmt` | Checks return value via `CanAssign(valType, expectedRet)` (`L584`) |
| Backend Gate (FE) | `compiler/poc/internal/checker/backend_caps.go` | `verifyFnBackendCaps`, `c11UnsupportedTypeReason` | **Gates** `capPosParam` and `capPosReturn` for `&[T]` (`L557-559`) |
| CFG Builder | `compiler/poc/internal/cfg/builder.go` | `CompSliceView`, `sliceCoercionElem`, `emitCallExpr` | Emits `CompSliceView` for `&arr` `BorrowExpr` (`L3206`) and `.as_slice()` (`L3420`) |
| Borrow & Provenance | `compiler/poc/internal/borrow/provenance.go` | `InferAndVerifyProvenanceWithFFI`, `FuncSummary`, `checkReturnOriginsValid`, `checkCallProvenanceAndDisjointness` | Full ADR-011 Strategy B candidate-origin-set + Tarjan SCC analysis |
| Borrow Flow | `compiler/poc/internal/borrow/loans.go` | `buildLoanFlowWithSummariesAndFFI`, `transferCarrierBlock`, `typeHasRef` | Propagates `OriginSet` across `OpCall` (`L691-773`) and `OpReturn` (`L775-783`) |
| TIR | `compiler/poc/internal/tir/types.go`, `verify.go` | `TypeSlice`, `Function`, `OpCall`, `TermReturn`, `Verify` | Already models `&[T]` params/returns/calls structurally |
| TIR Lowering | `compiler/poc/internal/tir/lower/lower.go` | `lowerCallStatement`, `emitComputeOps` (`CompSliceView`), `TermReturn` | Lowers `OpCall` (`L1308`), `ProjSubslice` (`L1469`), `TermReturn` (`L1774`) |
| C11 Types | `compiler/poc/internal/codegen/c11/types.go` | `MapType` | **Gates** `PosParam` and `PosReturn` for `&[T]` (`L105-110`) |
| C11 Caps | `compiler/poc/internal/codegen/c11/capabilities.go` | `validateFunctionCaps`, `isFFISafeType` | Calls `MapType` on params/returns (`L132-139`); gates slice FFI (`L806-809`) |
| C11 Emitter | `compiler/poc/internal/codegen/c11/emitter.go` | `emitProgram`, `emitAggregateTypedefs`, `buildFuncSignature`, `emitCall`, `TermReturn` | Emits typedefs (`L171`), prototypes (`L198`), calls (`L2320`), returns (`L2816`) |

---

## 3. Current Supported Reference-Return Behavior

WON already supports returning ordinary shared/mutable references (`&T`, `&mut T`) and structs/tuples containing references under ADR-011 Strategy B:

1. **Candidate-Origin Sets (`OriginSet` in `borrow/loans.go`)**: Every reference-carrying temporary tracks `Loans map[LoanID]bool`, `Params map[int]bool`, `Static bool`, and `Unknown bool`.
2. **Interprocedural Fixed Point (`borrow/provenance.go#L240-298`)**: `computeCallGraphSCCs` orders callees before callers via Tarjan SCC; `collectFunctionReturnSummary` computes `FuncSummary{ParamIndices, HasStatic, Unknown, FieldProvs}` monotonically until convergence.
3. **Return Validation (`checkReturnOriginsValid`, `provenance.go#L703-830`)**:
   - Local loans (`tgt.paramIdx < 0`) are rejected with `WON-MEM-003` (local reference escape).
   - Unknown or raw-pointer-derived origins are rejected with `WON-MEM-003`.
   - Parameter-derived origins (`tgt.paramIdx >= 0` or `Orig.Params`) are accepted for shared returns (`!isMut`).
4. **Call-Site Substitution (`transferCarrierBlock` `cfg.OpCall`, `loans.go#L691-773`)**: For each `pIdx` in `calleeSummary.ParamIndices`, the caller merges `env.temps[st.ArgTemps[pIdx]]` into the call result's `OriginSet`, binding the returned reference to the caller's actual `LoanID`s so NLL keeps the caller's backing storage borrowed.

Because `&[T]` is represented in the type system as `KindRef` (`Elem: KindSlice`), `typeHasRef` (`loans.go#L857`) **already classifies `&[T]` as a reference carrier**.

---

## 4. Slice Parameter ABI Proposal

### Alternatives Evaluated

| Option | C11 Parameter Signature | Correctness & ABI | Complexity | ADR-011 / Consistency |
|---|---|---|---|---|
| **A (Recommended): Descriptor by value** | `_won_slc_<id>_t param` | Copies 16-byte `{ const T* ptr; size_t len; }` descriptor; zero copy of backing elements; matches `&str` (`_won_str_t`) and `SysV AMD64` 2-register struct passing | Minimal (`MapType` returns `_won_slc_<id>_t` for `PosParam`) | Matches `&str` convention and `ADR-012 D4` |
| **B: Pointer to descriptor** | `const _won_slc_<id>_t* param` | Extra indirection on every slice access; requires materializing lvalue storage for rvalue subslices (`f(s[1..3])`) | High (special-case deref in `emitCall`/`placeCExpr`) | Diverges from `_won_str_t` |

**Recommendation**: **Option A (Descriptor by value)**. Copying the 16-byte `{ const T* ptr; size_t len; }` struct copies only the view metadata, **never** the backing array elements. No public C ABI is promised (`_won_slc_<id>_t` remains internal). **Owner approval**: Not required (consistent with existing `slice-abi.md` D1/D3 and `ADR-012` `&str` ABI), unless owner wishes to record ABI confirmation.

---

## 5. Slice Return ABI Proposal

### Alternatives Evaluated

| Option | C11 Return Signature | Correctness & ABI | Complexity |
|---|---|---|---|
| **A (Recommended): Descriptor by value** | `_won_slc_<id>_t fn(...)` | Returns 16-byte descriptor in registers (`RAX`/`RDX` on x86_64 SysV ABI); works seamlessly with `TermReturn` and nested calls `g(f(s))` | Minimal (`MapType` returns `_won_slc_<id>_t` for `PosReturn`) |
| **B: Out-parameter** | `void fn(_won_slc_<id>_t* out, ...)` | Breaks uniform `emitCall` expression lowering (`temp = fn(...)`) | High (ABI rewrite) |

**Recommendation**: **Option A (Descriptor by value)**. No heap allocation, no `Drop` glue (`NeedsDrop == false`), and backing storage remains owned by the caller.

---

## 6. Candidate-Origin-Set Provenance Model

Per **ADR-011**, no Rust-style `'a` lifetime annotations are introduced. The existing `FuncSummary` and `OriginSet` model handles slice functions without a parallel borrow checker:

- `fn identity(values: &[i32]) -> &[i32]: values` → `FuncSummary.ParamIndices = {0}`.
- `fn middle(values: &[i32]) -> &[i32]: values[1..3]` → `CompSliceView` preserves `values`'s `OriginSet` on the resulting view temporary → `FuncSummary.ParamIndices = {0}`.
- `fn forward(values: &[i32]) -> &[i32]: identity(values)` → `OpCall` substitutes `identity`'s `{0}` with `values`'s origin → `FuncSummary.ParamIndices = {0}`.
- `fn invalid() -> &[i32]: let local = [10, 20, 30]; local.as_slice()` → `local.as_slice()` carries `LoanID` targeting `local` (`paramIdx == -1`) → `checkReturnOriginsValid` rejects with **`WON-MEM-003`**.

---

## 7. Call-Site Provenance Substitution

At a call site `let out = f(a.as_slice())`:
1. `a.as_slice()` creates `Loan L` on `a` (`OpBorrowShared`).
2. `OpCall` merges `arg[0]`'s `OriginSet{Loans: {L}}` into `out`'s `OriginSet` (`loans.go#L698-704`).
3. `liveness.go` keeps `L` live until the last NLL use of `out`.
4. Any conflicting `&mut a`, move of `a`, or drop of `a` while `out` is live is rejected (`WON-MEM-004` / `WON-MEM-001`).

### Critical Coercion Gap Identified in `cfg/builder.go`
Currently, `cfg/builder.go#L3206` emits `CompSliceView` **only** when the AST node is `*ast.BorrowExpr` (`&arr`) or `.as_slice()`. If a caller passes an already-bound `let r: &[i32; 3] = &arr; take(r)` or returns `r` from `fn f(r: &[i32; 3]) -> &[i32]: r`, `checker` accepts it via `CanAssign(&[T; N], &[T])`, but `cfg/builder.go` would pass `&[i32; 3]` without `CompSliceView`, causing a C11 type mismatch!

**Design Alternatives for `&[T; N] -> &[T]` Coercion at Call/Return**:
- **Option 1 (Recommended)**: Insert `CompSliceView` in `cfg/builder.go` (`emitCallExpr` arguments and `lowerReturnStmt` / implicit return) whenever `exprType` is `&[T; N]` and contextual target type (callee param or function return) is `&[T]`.
- **Option 2**: Reject pre-bound `&[T; N]` variable coercion in `backend_caps.go` (`WON-GEN-002`) and only allow direct `&arr` / `arr.as_slice()`.
- **Recommendation**: **Option 1** — small, uniform, prevents silent C11 mismatch, and preserves exact borrow `OriginSet` on the coerced temporary.

---

## 8. Multiple-Parameter Return Semantics

For `fn choose(flag: bool, left: &[i32], right: &[i32]) -> &[i32]`:
- `joinCarrierEnvs` (`loans.go#L245`) unions `OriginSet` across CFG join points.
- `FuncSummary.ParamIndices` becomes `{1, 2}` (both `left` and `right`).
- At caller `let out = choose(cond, a.as_slice(), b.as_slice())`, `out` carries loans on **both** `a` and `b` conservatively while `out` is live.
- **Alternative (Rejected)**: Path-sensitive / flow-dependent return types (would require dependent/refinement types beyond ADR-011). Conservative union in `FuncSummary.ParamIndices` is sound, deterministic, and already implemented.

---

## 9. Branch and Control-Flow Behavior

- Early returns (`if cond: return a`), `else` branches, and loops (`for x in s`) flow through `transferCarrierBlock` and `collectFunctionReturnSummary`.
- If **any** reachable return path returns a local-array slice (`if cond: return local.as_slice() else: return param`), `FuncSummary` or `checkReturnOriginsValid` sees the local `LoanID` and fails closed with `WON-MEM-003`.

---

## 10. Empty-Slice and ZST Provenance Behavior

- **Empty slices (`{NULL, 0}`)**: Runtime `ptr == NULL` does **not** grant `'static` or global lifetime. An empty subslice `param[0..0]` still carries `OriginSet{Params: {0}}`; an empty local array `let z: [i32; 0] = []; z.as_slice()` still carries a local `LoanID` and is rejected with `WON-MEM-003` if returned.
- **ZST slices (`{NULL, len}`)**: Same semantic provenance rules as non-ZST slices. At runtime, `_won_slc_<id>_t` is passed/returned by value with `ptr = NULL, len = logical_length`; no pointer arithmetic or dereference occurs.

---

## 11. Borrow-Checker Integration

- **No duplicate borrow checker**: Reuse `internal/borrow` (`AnalyzeProgramWithFFI`, `InferAndVerifyProvenanceWithFFI`, `AnalyzeBorrowConflicts`).
- **Verify `checkReturnOriginsValid` for direct parameter return**: Ensure `validateParamDerefChainAuthority` handles `OriginSet{Params: {i}}` cleanly when `s: &[T]` is returned directly without an intermediate `OpBorrow` loan.
- **No `Drop` glue**: `IsCopy == false` for `TypeSlice`? Note `TypeRef{IsMut: false, ...}` is a shared borrow (`NeedsDrop == false`). No `OpDrop` is emitted for borrowed slice descriptors.

---

## 12. TIR Changes

- **No new TIR opcodes or types required.** `tir.Function`, `tir.OpCall`, `tir.TermReturn`, and `tir.TypeRef{IsMut: false, Elem: TypeSlice}` already represent slice parameters, returns, and calls.
- `tir.Verify` continues validating structural and type invariants (including matching `OpCall` arg types against callee `ParamTypes` and `TermReturn` operand against `ReturnType`).
- **Invariant**: TIR verifier does **not** attempt lifetime/provenance proofs; `borrow` remains the sole authority for lifetime safety.

---

## 13. C11 Emitter Changes

1. **`compiler/poc/internal/codegen/c11/types.go` (`MapType`, `L105-110`)**: Remove `PosParam` and `PosReturn` errors for read-only `&[T]`, returning `fmt.Sprintf("_won_slc_%d_t", tid), nil`. Keep `&mut [T]` rejected.
2. **`compiler/poc/internal/codegen/c11/emitter.go`**:
   - Confirm `emitProgram` pre-populates `c.layoutOf(fn.ReturnType)` and `c.layoutOf(pt)` (`L124-133`) BEFORE `emitAggregateTypedefs()` (`L171`) and prototypes (`L198`), so `_won_slc_<id>_t` typedefs are always declared before any function prototype using them.
   - `buildFuncSignature`, `emitCall`, `TermReturn` already handle struct-by-value params/returns cleanly.
3. **`compiler/poc/internal/codegen/c11/capabilities.go`**:
   - `validateFunctionCaps` (`L132-139`) will automatically accept `&[T]` params/returns once `MapType` allows `PosParam`/`PosReturn`.
   - `isFFISafeType` (`L806-809`) **must remain `false`** for `TypeSlice` (slice FFI stays `WON-GEN-002`).
4. **`compiler/poc/internal/checker/backend_caps.go` (`c11UnsupportedTypeReason`, `L557-563`)**:
   - Remove `pos == capPosParam || pos == capPosReturn` gate for read-only `&[T]`.
   - Decide whether to keep scalar-only element gate (`c.isC11Scalar`) or align with `c11` backend's already-implemented struct/array/ZST slice element support (recommend aligning via a small helper or keeping scalar-only if bounded; note `slice_zst_test.go` tests ZST slices directly via `c11`, bypassing `wonc` CLI!).

---

## 14. Diagnostic Behavior

| Scenario | Package | Diagnostic Code |
|---|---|---|
| Local array / temporary slice returned (`fn f() -> &[T]`) | `internal/borrow` | `WON-MEM-003` (local reference escape) |
| Branch returning local slice + param slice | `internal/borrow` | `WON-MEM-003` |
| Caller mutates/moves/drops owner while returned slice live | `internal/borrow` | `WON-MEM-004` / `WON-MEM-001` |
| `&mut [T]` param/return | `checker` / `c11` | `WON-GEN-002` |
| Slice FFI param/return | `checker` / `c11` | `WON-GEN-002` |
| Argument type mismatch (e.g. `&[u8]` passed to `&[i32]`) | `checker` | `WON-TYP-001` |
| Statically out-of-bounds index on known-length slice | `checker` | `WON-TYP-008` |

---

## 15. Positive and Negative Test Matrix

- **Positive (Native C11 Execution + GCC/Clang ASan/UBSan)**:
  1. Identity `fn id(s: &[i32]) -> &[i32]` + indexing/iteration on returned slice.
  2. Scalar consumer `fn sum(s: &[i32]) -> i64` called with `arr.as_slice()` and `&arr` coercion.
  3. Subslice return `fn mid(s: &[i32]) -> &[i32]: s[1..3]` + nested subslicing.
  4. Multi-hop forwarding `f1(f2(s))`.
  5. Multiple independent slice params `fn dot_like(a: &[i32], b: &[i32]) -> i32`.
  6. Branch-dependent origin `fn choose(flag: bool, a: &[i32], b: &[i32]) -> &[i32]`.
  7. Empty slice return (`s[0..0]`, zero-len array) + ZST slice return (`&[Empty]`).
  8. Caller backing array remains valid and properly dropped/usable after returned slice's NLL ends.
- **Negative (`borrow` / `checker` / `c11` assertions)**:
  1. Return view of local array (`WON-MEM-003`).
  2. Return view of local temporary (`WON-MEM-003`).
  3. Branch returning local slice on one arm (`WON-MEM-003`).
  4. Move or `&mut` borrow of caller array while returned slice is live (`WON-MEM-001` / `WON-MEM-004`).
  5. Slice passed/returned in `extern "C"` FFI (`WON-GEN-002`).
  6. `&mut [T]` param/return (`WON-GEN-002`).

---

## 16. Sanitizer and CI Requirements

- Authoritative CI remains Linux (`ubuntu-latest`) with `WON_REQUIRE_SANITIZERS=1` and independent **GCC** and **Clang** ASan+UBSan suites (with `detect_leaks=1`).
- macOS remains a development host only; local Apple Clang ASan passes do not substitute for Linux CI.

---

## 17. Explicit Unsupported Cases

Remain fail-closed (`WON-GEN-002`): `&mut [T]`, owning `Vec[T]`, slice FFI, slice comparison (`==`/`!=`), `.capacity()`, range-expression iteration (`for i in 0..10`), arbitrary non-array aggregate slice sources, generic slice functions, and public C ABI guarantees.

---

## 18. Ratified Owner Architectural Decisions (D1–D6)

On **December 7, 2026**, the KitiLab project owner ratified the following six decisions for Phase 2C.4:

- **D1 — Contextual Array-to-Slice Coercion (`APPROVED`)**: Use type-checked coercion metadata to generate `CompSliceView` at appropriate call and return boundaries. Preserve source borrow provenance; do not rely exclusively on AST syntax patterns. Ordinary `&arr` semantics remain unchanged.
- **D2 — Slice Element Capabilities (`APPROVED WITH RESTRICTIONS`)**: Frontend checker and C11 backend must enforce a consistent capability policy. Initially support concrete element types already proven through native execution (including approved ZST behavior). Do not automatically enable arbitrary struct or array element types merely because layout calculation succeeds; expand only with complete native tests covering layout, indexing, ownership, and destruction. Unsupported element types remain fail-closed (`WON-GEN-002`).
- **D3 — References Inside Aggregate Returns (`DEFERRED`)**: Keep `UnsupportedAggRef = true` and `WON-SEM-010`. Direct slice parameters and returns are the scope of Phase 2C.4.
- **D4 — Internal Slice Function ABI (`APPROVED`)**: Use `_won_slc_<type-id>_t` descriptors passed and returned by value in the internal Linux x86_64 LP64 C11 backend. Only the descriptor is copied; backing elements are not copied; no ownership transfer, allocation, or `Drop` occurs. No public C ABI stability promise; slice FFI remains unsupported.
- **D5 — Provenance (`APPROVED`)**: Reuse ADR-011 Strategy B candidate-origin-set analysis, existing `FuncSummary`, `OriginSet`, call-site substitution, and NLL. Branch-dependent returns conservatively union candidate parameter origins. Empty and ZST slice pointers never imply static lifetime.
- **D6 — Bounded Implementation Order (`APPROVED`)**:
  1. Verify `validateParamDerefChainAuthority` against direct `OriginSet.Params` return provenance; add focused tests before enabling support.
  2. Implement and test CFG contextual slice coercion.
  3. Implement slice function parameters.
  4. Implement slice returns and call-site provenance substitution.
  5. Complete native execution and safety verification.

---

## 19. Dependency-Ordered Implementation Milestones

1. **2C.4.1 — Provenance Verification & CFG Contextual Coercion (`IMPLEMENTED`)**: Verified `validateParamDerefChainAuthority` on direct `OriginSet.Params` slice returns + subslices + multi-param `choose` + caller NLL (`liveness.go` root-carrier fix); implemented and tested `CompSliceView` contextual coercion at call and return boundaries in `internal/cfg/builder.go`.
2. **2C.4.2 — Slice Function Parameters (`IMPLEMENTED`)**: Unlocked `PosParam` in `c11/types.go` and `capPosParam` in `checker/backend_caps.go` with consistent element capability policy (D2); verified typedef-before-prototype ordering and descriptor-by-value C11 execution; slice returns and slice FFI remain fail-closed.
3. **2C.4.3 — Slice Returns & Call-Site Substitution (`IMPLEMENTED`)**: Unlocked `PosReturn` in `c11/types.go` and `capPosReturn` in `checker/backend_caps.go` with consistent D2 element capability and D3 aggregate-return fail-closed enforcement; verified Strategy B `FuncSummary`, call-site origin substitution, multi-origin `choose` unions, NLL release, and native C11 return-by-value execution.
4. **2C.4.4 — Native Execution, Sanitizer & CLI Suites (`IMPLEMENTED`)**: Verified via `internal/borrow/slice_provenance_test.go`, `internal/cfg/slice_coercion_test.go`, `internal/codegen/c11/slice_param_test.go`, `internal/codegen/c11/slice_return_test.go`, `internal/checker/slice_test.go`, and `tests/slice_cli_test.go` (`wonc check`/`wonc build`, native execution, GCC & Clang ASan/UBSan/LSan on Linux CI `47820074996` with `WON_REQUIRE_SANITIZERS=1`, and `FuzzSliceViewAndBounds`).

---

## 20. Acceptance Criteria

- All positive cases compile via `wonc build` and execute with exact stdout and exit status under both GCC and Clang on Linux CI (`-std=c11 -pedantic-errors -Wall -Wextra -Werror`, ASan+UBSan+LSan clean).
- All negative cases fail closed with exact expected diagnostics (`WON-MEM-003`, `WON-MEM-004`, `WON-MEM-001`, `WON-GEN-002`, `WON-TYP-001`).
- Zero regressions in existing String, aggregate, ownership, Drop, and FFI suites.
