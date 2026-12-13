# Phase 3 Trait System, Generics & User-Defined Drop

Date: 2026-12-13  
Status: `IMPLEMENTED` (Verified in self-hosted `compiler/wonc/` via `tests/golden/phase3_traits_drop` under native, ASan+UBSan, and strict Clang).

## 1. Trait Declarations, Implementations & Static Dispatch

- **Syntax**: `trait Name:` with method signatures and `impl Name for Type:` blocks parsed into `nk_trait_decl` and `nk_impl_trait` AST nodes (`compiler/wonc/parser/parser.won`).
- **Coherence & Completeness (`compiler/wonc/checker/checker.won`)**:
  - `WON-TRT-001`: Rejects duplicate `impl Trait for Type` blocks for the same `(Trait, Type)` pair before symbol registration.
  - `WON-TRT-002`: Rejects any `impl Trait for Type` missing one or more methods required by `trait Trait`.
- **Zero-Cost Static Dispatch**: Trait methods lower directly to C11 functions with `&self` / `&mut self` receiver pointers — zero vtables or dynamic dispatch overhead.

## 2. Deterministic User-Defined `impl Drop`

- `impl Drop for Type:` emits a dedicated `void <Type>__Drop__drop(<Type>* self)` destructor (`compiler/wonc/codegen/c11.won`).
- Locals of types implementing `Drop` are collected per lexical scope and destroyed in **strict reverse LIFO declaration order** at scope exit (`tests/golden/phase3_traits_drop` verifies `g3 -> g2 -> g1` via atomic sequence `321` under ASan+UBSan).

## 3. Generics & Error Propagation

- `Option[T]`, `Result[T, E]`, `?` propagation, and `match` payload extraction compile natively with strict Clang compliance (`tests/golden/wp13_codegen_parity`).
- Dynamic trait objects (`dyn Trait`) and general HKTs remain `PLANNED` for Phase 4+.
