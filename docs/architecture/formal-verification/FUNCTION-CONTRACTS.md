# WON Function Contracts & Specifications

## Design Goals

Contracts in WON must be readable by both human engineers and AI agents, checkable statically where proofs exist, and erasable (or optionally compiled to debug assertions) at runtime.

## Proposed Surface Syntax (Experimental)

Contracts attach to `fn` declarations without altering call-site syntax:

```won
fn clamp_index(idx: i64, len: i64) -> i64
    requires len > 0
    ensures result >= 0 and result < len
    ensures (idx >= 0 and idx < len) implies result == idx
:
    if idx < 0:
        return 0
    if idx >= len:
        return len - 1
    return idx
```

### Clause Vocabulary

- `requires <pred>`: Precondition obligation discharged by every caller.
- `ensures <pred>`: Postcondition obligation discharged by the callee body (with `result` bound to the return value).
- `invariant <pred>`: Inductive property preserved across every loop iteration.
- `decreases <expr>`: Well-founded non-negative integer measure proving loop or recursion termination.
- `pure` / capability fence: Guarantees the function invokes no capabilities outside its declared mask (e.g., `cap::none` or `cap::stdlib`).

## Ownership & Separation Framing

Because `wonc` already enforces exclusive `&mut` aliasing and affine ownership, heap-framing obligations are dramatically simpler than in raw C:

- Two distinct `&mut` parameters are disjoint by typing, avoiding manual separation-logic disjointness boilerplate for standard safe WON code.
- Unsafe blocks (`unsafe:`) require explicit manual framing obligations and cannot be discharged automatically by the safe subset checker.

## Verification Condition Generation (VCGen)

For each annotated function, a future `wonc verify --emit-vc` pass lowers TIR + contracts into a canonical JSON verification-condition bundle (matching `experimental/formal_verify/schema.py`), which is then handed to an untrusted solver/prover and independently validated by the standalone proof checker.
