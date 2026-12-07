# Phase 3 Trait System, Generics, Conditional Copy & Drop Design

Date: 2026-12-08
Status: **PROPOSED / PARTIAL** (Generic structs & `wonc0` C11 lowering `IMPLEMENTED AND VERIFIED`; General Traits, Conditional Copy, User `impl Drop`, and `From`/`Into` `?` conversion remain `SPECIFIED / PENDING OWNER APPROVAL` before changing core language semantics).

## 1. Generics & Monomorphization

- Generic structs (`Option[T]`, `Result[T, E]`, user `Pair[A, B]`) monomorphize to concrete typed descriptors (`_won_struct_<name>_<mangled_args>_t`) with zero runtime type erasure overhead.
- Deterministic specialization identity ensures identical instantiations map to a single C11 struct definition.

## 2. General Trait System & Coherence (Proposed)

- **Trait Declarations & Impls**: `trait Name: fn method(&self, ...) -> R` and `impl Name for Type: ...`.
- **Coherence & Orphan Rules**: Either the trait or the implementing type must be local to the defining crate/module; duplicate `impl` blocks for the same `(Trait, Type)` pair are rejected deterministically.
- **Dispatch**: Static monomorphized dispatch (`Type__Trait__method`) by default; dynamic trait objects (`dyn Trait`) remain deferred per roadmap.

## 3. Conditional Copy

- A generic aggregate `Wrapper[T]` satisfies `Copy` if and only if all non-zero-sized fields `T` satisfy `Copy` (no active `&mut T`, no owning heap handles without `Copy`).

## 4. User-Defined `impl Drop` & Error Conversion (`WON-ERR-002`) — Owner Approval Required

- Deterministic LIFO lexical & field destruction order, exactly-once invocation across normal exit and `?` early return, forbidding partial moves out of `&mut self` inside `drop`.
- `From[E_inner]` for `E_outer` in `?` propagation: fails closed with `WON-ERR-002` whenever multiple `From` paths apply or no unambiguous conversion exists.
- Formal owner sign-off is required before enabling user `impl Drop` in stable `wonc` codegen.
