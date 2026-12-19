# WON Formal Verification Roadmap

## Phase 0 — Architectural Foundation & Isolated Prototype (`4.7.A`, Current)

- Complete the 8-document formal verification architecture specification under `docs/architecture/formal-verification/`.
- Ship an isolated, zero-interference proof-certificate checker prototype under `experimental/formal_verify/` covering:
  - Decidable linear integer arithmetic & interval bounds (`0 <= idx < len`).
  - Function pre/postcondition discharge (`requires` -> `ensures`).
  - Structural TIR-to-KATS instruction refinement witnesses.
  - Adversarial negative test suite proving forged/incomplete certificates fail closed.

## Phase 1 — `wonc verify --emit-vc` (Target: `4.7.B`)

- Add opt-in `requires` / `ensures` / `invariant` contract parsing to `wonc` behind `--experimental-contracts` (zero impact on standard builds).
- Emit canonical `won.proof/v1` verification conditions from TIR for pure (`cap::none` / `cap::stdlib`) functions.
- Port the minimal proof checker to native WON/C11 (`< 1,500 LOC`) with zero Python dependency.

## Phase 2 — Verified Pure Stdlib Core (Target: `4.7.C`)

- Attach checked bounds and overflow-freedom certificates to high-value pure stdlib modules:
  - `std::collections::vec` (`ByteBuf`, `I64Buf` indexing & capacity growth)
  - `std::collections::hashmap` (probe termination & bucket bounds)
  - `std::crypto::sha256` (buffer bounds & padding invariants)
- Integrate certificate verification into `tools/verify_all.sh` as an optional gate.

## Phase 3 — KATS Translation Validation & External Prover Export (Target: `4.8.x`)

- Emit KATS backend refinement witnesses for verified functions (instruction selection + register allocation equivalence).
- Add `won.proof/v1` export adapters for Lean 4 / MM0 so teams requiring deep nonlinear or cryptographic functional-correctness proofs can check them externally and attach signed attestations.
