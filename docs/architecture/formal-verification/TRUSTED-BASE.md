# Trusted Computing Base (TCB) & Threat Model

## Explicit TCB Inventory

When a WON function carries a verified `won.proof/v1` certificate, the user's trust reduces to the following minimal components:

1. **The Standalone Proof Checker** (`experimental/formal_verify/checker.py` in `4.7.A`; future minimal C11/WON native checker `< 1,500 LOC`).
2. **The VC Extractor** (once integrated into `wonc`, audited to ensure emitted obligations faithfully reflect the TIR AST).
3. **Unverified Backend / Linker Layers** (until Phase 3 KATS refinement is complete, `wonc`'s KATS/C11 codegen and system linker remain in the TCB).
4. **Runtime Containment (`--seal-caps`)**: Linux kernel `seccomp-BPF` and `Landlock` enforcement, which remains active even for verified code.

## Unchecked Environmental Assumptions

Consistent with formal-verification best practices, machine-checked software proofs **do not** rule out:

- CPU microarchitectural bugs, speculative execution side channels, or rowhammer/ECC memory corruption.
- Operating system kernel vulnerabilities or compromised dynamic loaders/linkers.
- External tampering via debuggers (`ptrace`), `/proc/self/mem`, or privileged host modification.
- Unverified `unsafe:` blocks or external C libraries imported via `#import` (which are explicitly flagged by `won audit` and `won_seal_audit`).
- Resource exhaustion (stack overflow, OOM killer), which terminates execution rather than silently violating safety invariants.

## Mandatory Soundness Discipline

- **No silent proof skipping**: Missing or malformed certificates always fail closed.
- **Negative testing as a first-class gate**: Every checker release must pass adversarial negative tests attempting to forge bounds, drop premises, flip inequalities, or spoof refinement steps.
