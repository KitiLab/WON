# TIR-to-KATS Backend Refinement

## Problem Statement

Proving a contract at the TIR level guarantees source-level correctness only if the KATS native backend emits machine code that refines the TIR semantics. A compiler bug in instruction selection, register allocation, or peephole optimization could otherwise invalidate source proofs.

## Refinement Relation (`IsRefinedBy`)

Let $P_{\text{TIR}}$ be a verified TIR function and $M_{\text{KATS}}$ be the emitted native x86-64 / AArch64 machine code. $M_{\text{KATS}}$ refines $P_{\text{TIR}}$ if for every non-trapping execution of $P_{\text{TIR}}$ from an initial state satisfying its precondition:

1. Every observable trace event (return value, memory writes to live owned buffers, or permitted capability syscalls) produced by $M_{\text{KATS}}$ is permitted by $P_{\text{TIR}}$.
2. No unmodeled hardware trap (division by zero, null dereference, out-of-bounds memory access) occurs in $M_{\text{KATS}}$ when $P_{\text{TIR}}$ does not trap.
3. Stack exhaustion is explicitly modeled as a bounded-resource termination condition in the threat model (see [TRUSTED-BASE.md](TRUSTED-BASE.md)).

## Practical Path: Translation Validation over Full Compiler Verification

Verifying the entire KATS compiler once-and-for-all requires modeling every pass in a heavy proof assistant. Instead, WON targets **per-function translation validation**:

- **Phase 1 (Prototype, `4.7.A`)**: Structural instruction-level refinement witnesses for pure arithmetic and bounds-checked TIR operations lowered to KATS virtual instructions.
- **Phase 2**: Register-allocation liveness & spill equivalence certificates checked after KATS regalloc.
- **Phase 3**: Symbolic execution / SMT-backed equivalence checks between KATS IR and emitted x86-64/AArch64 instruction encodings for verified functions (`std::crypto::sha256`, `std::collections::vec`, capability enforcement shims).
