# Minimal Standalone Proof Checker Design

## Core Principle: Never Trust Proof Search

The single highest-leverage soundness lesson from production proof assistants is that **elaborators, caches, and solvers are large and bug-prone, whereas a proof checker must be small, stateless, and ruthlessly skeptical**.

## Architecture Comparison Evaluated for WON

| Option | Approach | TCB Size | Build Time | Fit for WON |
| :--- | :--- | :--- | :--- | :--- |
| **Option 1 (Selected for Phase 1)** | Standalone minimal native checker over decidable proof certificates | ~300–1,500 LOC | < 1s | Ideal: zero heavy dependencies, auditable in one sitting |
| **Option 2 (Phase 3 Interop)** | Export VCs to external mature checkers (Lean 4 / MM0) | External kernel | Minutes | Strong complement for deep nonlinear/cryptographic proofs |
| **Option 3 (Rejected)** | Custom full-spectrum cubical/dependent type theory elaborator | 400k+ LOC | Hours | Violates WON's zero-bloat, fast-bootstrap philosophy |
| **Option 4 (Certificate Format)** | Restricted decidable certificate calculus (linear arithmetic, intervals, bounds, structural TIR steps) | Included in Option 1 | < 1s | Deterministic, fast, zero cache-poisoning surface |

## Certificate Format (`won.proof/v1`)

A proof certificate is a self-contained, immutable JSON (or binary) document binding:

1. **`obligation`**: The exact verification condition (typed variables, hypotheses, goal predicate, and optional TIR->KATS refinement pair).
2. **`steps`**: A finite, topologically ordered sequence of elementary inference steps:
   - `assume`: cites a named hypothesis verbatim.
   - `interval_bound`: derives `[lo, hi]` bounds from variable ranges or constants.
   - `linear_comb`: non-negative integer Farkas combination of linear inequalities proving a target inequality or contradiction.
   - `case_split`: exhaustive boolean split on a decidable predicate `P` and `not P`.
   - `bounds_discharge`: proves `0 <= idx < len` from previously derived steps.
   - `kats_refine`: verifies a 1-to-1 structural lowering rule from a TIR instruction to a KATS instruction sequence with preserved operand semantics.
3. **`conclusion`**: Must match `obligation.goal` structurally—no implicit coercions, no unchecked caches, no "trust me" axioms.

## Anti-Cache-Poisoning Rule

The checker maintains **zero persistent proof cache** between runs. Every certificate is re-verified from scratch against the exact obligation hash (`SHA-256`).
