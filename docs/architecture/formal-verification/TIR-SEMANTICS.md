# WON TIR Operational Semantics

## Scope

WON's compiler (`wonc`) lowers parsed ASTs through type checking, ownership/borrow verification, and drop elaboration into **TIR** (Typed Intermediate Representation). Defining formal semantics at the TIR level eliminates syntactic sugar while retaining full type, ownership, and capability annotations.

## Core Semantic Domain

A TIR program state is a tuple $\langle H, S, K, C \rangle$:

- **$H$ (Heap / Owned Memory)**: Partial map from allocation IDs and byte offsets to typed values, partitioned by ownership tokens (affine/linear resources enforced by `wonc`'s borrow checker).
- **$S$ (Local Frame Stack)**: Typed register/local bindings for the active call frame.
- **$K$ (Continuation / Control Stack)**: Return targets and explicit drop-elaborated cleanup scopes.
- **$C$ (Capability Set)**: Static capability mask (`cap::none`, `cap::stdlib`, `cap::fs`, `cap::net`, etc.) constraining which external effects a transition may invoke.

## Small-Step Evaluation Rules (Subset v0)

In the initial decidable subset (implemented in `experimental/formal_verify/`), TIR operations are pure and deterministic:

1. **Fixed-Width Signed Integers (`i64`)**: Operations are explicitly parameterized by overflow semantics:
   - Checked arithmetic (`add_checked`, `sub_checked`, `mul_checked`) transitions to a defined trap state if the mathematical result falls outside $[-2^{63}, 2^{63}-1]$.
   - Wrapping arithmetic (`add_wrap`, etc.) reduces modulo $2^{64}$ in two's complement.
2. **Bounds-Checked Indexing**: `load(arr, idx)` requires $0 \le \text{idx} < \text{len}(\text{arr})$; otherwise it transitions to a defined trap (never undefined memory access).
3. **Structured Control Flow**: `if`/`else`, counted `while` loops with explicit loop invariants and termination measures (`decreases`), and non-recursive or well-founded recursive calls.

## Effect & Nondeterminism Model

- **Pure Compute Functions (`cap::none` / `cap::stdlib`)**: Modeled as total or trapping deterministic state transformers over $\langle H, S \rangle$ with no external I/O transitions.
- **Effectful Functions (`cap::fs`, `cap::net`, `cap::unsafe_ffi`)**: Modeled via an interaction/choice-tree transition layer where external syscalls yield symbolic environment events rather than concrete memory states, preserving compositional reasoning at module boundaries.
