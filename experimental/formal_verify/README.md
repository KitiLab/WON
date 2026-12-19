# WON Experimental Proof-Certificate Checker (`won.proof/v1`)

Isolated, zero-dependency Phase 0 prototype for WON's formal verification foundation.
It has **zero runtime or build-time impact** on stable `wonc` or `won`.

## What It Checks

1. **Linear Integer Arithmetic (`linear_comb`)**: Non-negative integer Farkas combinations of linear inequalities (`sum(a_i * x_i) <= rhs`), verifying that the weighted sum of cited premises yields the claimed inequality (with `rhs_sum <= target_rhs`).
2. **Array / Slice Bounds Safety (`bounds_discharge`)**: Proves `0 <= idx < len` (represented as `-idx <= 0` and `idx - len <= -1`) from previously verified facts.
3. **Structural TIR -> KATS Refinement (`kats_refine`)**: Verifies allowed 1-to-1 semantics-preserving lowering rules from pure TIR ops (`add_i64`, `sub_i64`, `cmp_lt`, `bounds_check`, `ret_i64`) to KATS instructions with matching operand registers and checked-bounds prerequisites.
4. **Stateless, Fail-Closed Discipline**: Zero persistent proof cache, strict obligation hash binding, and rejection of negative multipliers, uncited premises, mismatched conclusions, or unsound refinement rules.

## Run Tests

```bash
python3 experimental/formal_verify/test_checker.py
```
