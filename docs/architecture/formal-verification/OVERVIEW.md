# WON Formal Verification Architecture Overview

## Purpose

WON pairs compile-time ownership and capability safety with runtime containment (`--seal-caps` Silicon + Kernel Seal via seccomp-BPF and Landlock). Formal verification extends this defense-in-depth stack one layer further: machine-checkable proofs that critical WON functions satisfy their mathematical specifications and that the KATS native backend preserves those semantics in emitted machine code.

## Design Philosophy

1. **Small, Auditable Trusted Computing Base (TCB)**: Proof search and proof checking are strictly separated. Untrusted solvers, compiler passes, or AI assistants may generate candidate proof certificates; a tiny, standalone, deterministic proof checker validates them before acceptance.
2. **Incremental Adoption (Zero Disruption to `wonc`)**: Verification is opt-in per function or module. Unannotated WON code compiles identically with zero overhead.
3. **TIR-Centric Semantics**: Verification targets WON's Typed Intermediate Representation (TIR) rather than raw surface syntax, keeping the semantic surface compact and uniform across front-end sugar.
4. **Defense-in-Depth Pairing**: Static proofs never replace runtime isolation. Even verified binaries run under capability sealing (`--seal-caps`), bounding the blast radius of any unmodeled hardware, OS kernel, or FFI assumption.

## Architecture Layers

| Layer | Document | Responsibility |
| :--- | :--- | :--- |
| Semantic Core | [TIR-SEMANTICS.md](TIR-SEMANTICS.md) | Operational semantics of WON TIR (values, memory, ownership, trapping vs. UB-free ops) |
| Specifications | [FUNCTION-CONTRACTS.md](FUNCTION-CONTRACTS.md) | `requires` / `ensures` / `invariant` contract syntax and capability-aware framing |
| Certificate Checking | [PROOF-CHECKER.md](PROOF-CHECKER.md) | Standalone minimal checker design, certificate wire format, soundness guarantees |
| Backend Refinement | [KATS-REFINEMENT.md](KATS-REFINEMENT.md) | Translation validation and refinement from verified TIR to KATS machine code |
| Trust Boundaries | [TRUSTED-BASE.md](TRUSTED-BASE.md) | Explicit TCB inventory, threat model, and unchecked runtime assumptions |
| Prior Art Analysis | [RATTLE-RESEARCH.md](RATTLE-RESEARCH.md) | Engineering lessons from external verified-compiler architectures |
| Delivery Plan | [ROADMAP.md](ROADMAP.md) | Phased milestones from `4.7.A` prototype to verified stdlib and KATS refinement |
