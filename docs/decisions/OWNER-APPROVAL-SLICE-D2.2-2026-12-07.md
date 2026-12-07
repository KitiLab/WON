# KitiLab Owner Architectural Approval Record — Slice ABI D2.2 (2026-12-07)

> **Record ID**: OWNER-APPROVAL-SLICE-D2.2-2026-12-07  
> **Organization**: KitiLab  
> **Project**: WON Programming Language  
> **Approval Date**: December 7, 2026  
> **Status**: `APPROVED`  
> **Scope**: Formal Ratification of [`docs/design/slice-abi.md`](../design/slice-abi.md) §D2 & §D2.2 — Canonical Empty Slices and Zero-Sized Element Slice Representation  
> **Builds Upon**: [OWNER-APPROVAL-2026-11-24.md](OWNER-APPROVAL-2026-11-24.md) (`ADR-007`–`ADR-010`), [OWNER-APPROVAL-ADR-011-2026-11-25.md](OWNER-APPROVAL-ADR-011-2026-11-25.md) (`ADR-011`), [OWNER-APPROVAL-ADR-012-2026-11-28.md](OWNER-APPROVAL-ADR-012-2026-11-28.md) (`ADR-012`)

---

## 1. Executive Decision Summary

On **December 7, 2026**, the KitiLab project owner formally reviewed and approved the canonical empty slice and zero-sized element (`ZST`) slice representation documented in [`docs/design/slice-abi.md`](../design/slice-abi.md) (§D2 and §D2.2) and implemented in Phase 2C.3.0.2.

---

## 2. Approved Invariants

1. **Ordinary Empty Slices**: Ordinary empty slices (`&[T]` with length `0`, including empty sub-range views) use the canonical `{NULL, 0}` representation, with no global sentinel and no heap allocation.
2. **Non-Empty Zero-Sized Element Slices**: Non-empty slices whose element type is logically zero-sized use `{NULL, logical_length}`.
3. **No Pointer Arithmetic or Dereference**: No pointer arithmetic or dereferencing is permitted on a zero-sized element slice pointer.
4. **Bounds Validation & Dummy Value**: Indexing (`s[i]`) retains both compile-time (`WON-TYP-008`) and runtime (`_won_chk_idx_s` / `_won_chk_slice_range`) bounds validation and returns the established zero-sized dummy value.
5. **Logical Iteration**: Iteration (`for x in s`) executes `logical_length` iterations.
6. **`as_ptr()` Semantics**: `as_ptr()` returns `NULL` for logically zero-sized element slices.
7. **Language-Level Representation**: This is a WON language-level representation, not a guarantee of ABI compatibility with arbitrary foreign C APIs.
8. **Slice FFI Remains Unsupported**: Slice FFI parameters and return values remain fail-closed (`WON-GEN-002`) and unsupported.

---

## 3. Explicit Scope Boundaries

This approval does **not** authorize:

- Mutable slices (`&mut [T]`).
- Owning dynamic containers (`Vec[T]`).
- Slice creation from arbitrary non-array aggregates.
- Any new public C ABI stability guarantee.

All unimplemented constructs remain fail-closed (`WON-GEN-002`) until explicitly designed, implemented, and verified in CI.
