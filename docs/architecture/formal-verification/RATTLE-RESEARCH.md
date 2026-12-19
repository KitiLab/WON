# Engineering Lessons from External Verified-Compiler Architectures

## Summary of Comparative Analysis

Before designing WON's formal verification roadmap, we audited publicly available verified-compiler and proof-assistant architectures—specifically examining the design of `anthropics/rattle` (compiler + AnTT Cartesian cubical proof assistant + `x86-model`) alongside established systems such as CompCert, CakeML, and MM0.

## Key Architectural Findings

1. **The Cost of a Monolithic Custom Proof Assistant**:
   - Building a full-spectrum dependent/cubical type-theory elaborator (`antt-elab` ~410k LOC) plus dual kernels (`judge` ~17.2k LOC + ~8.2k LOC wire/door, `proved` ~16.6k LOC) requires 32 GiB RAM and 4–6 hours for a cold bootstrap on x86-64 Linux alone.
   - Adopting that weight directly into WON would destroy WON's core advantages: a ~260 KB native CLI, sub-second builds, and zero multi-gigabyte toolchain bloat.
2. **Where Real-World Soundness Bugs Actually Occur**:
   - Public soundness logs from AnTT recorded **591 wrong-yes issues** (including **31 false statements checked**: 4 in the main kernel, 1 in the old kernel, 5 in the elaborator, and **21 via proof caching**).
   - **Takeaway for WON**: Caching proof states across runs is a major soundness hazard. WON's checker is strictly stateless and re-checks certificates from scratch in milliseconds.
3. **What Works Exceptionally Well (Patterns Adopted in WON)**:
   - **MIR/TIR-level semantics** with explicit choice-tree / effect modeling cleanly separates pure computation from OS/FFI effects.
   - **Explicit threat modeling (`TRUSTED-BASE.md`)** that honestly documents non-faulting assumptions, stack-overflow termination, and hardware/kernel boundaries.
   - **Backend refinement (`IsRefinedBy`)** framing so source proofs connect to emitted native code rather than stopping at the front end.
   - **Dual-layer defense**: Pairing lightweight static proof certificates with WON's existing hardware/kernel `--seal-caps` isolation yields higher practical assurance per kilobyte than a monolithic uncontained verifier.

## Strategic Decision for WON

WON will **not** embed a multi-gigabyte custom cubical proof assistant. Instead, WON builds a lean, zero-bloat **proof-certificate checker** over decidable TIR/contract/refinement obligations (Phase 1 in `4.7.A`), with clean export bridges to external theorem provers (Lean 4 / MM0) for deep mathematical theorems in later phases.
