# WON Development Roadmap

> **Document Status**: `IMPLEMENTED` (Phase 0B–2C.4.4 `IMPLEMENTED`; `@repr(C)`/`@repr(packed)` Deferred per ADR-012)  
> **Author**: KitiLab Engineering  
> **Last Updated**: Phase 2C.4.4 (Slice Function APIs, Provenance Substitution & Sanitizer Suites Verified)

---

## Strategic Roadmap Overview

WON follows an empirical, milestone-driven development process divided into eight sequential phases (Phase 0 through Phase 7). Progress between phases requires meeting strict acceptance criteria validated by automated test suites, memory verifiers, and reproducible benchmarks.

```
Phase 0A ──► Phase 0B ──► Phase 1 ──► Phase 2 ──► Phase 3 ──► Phase 4 ──► Phase 5 ──► Phase 6 ──► Phase 7
  Repo       Vertical     Grammar     Core        Toolchain   Security    v1.0        Python      Ecosystem
Foundation    Slice        & AST    Compiler     & AI CLI    & Fuzzing   Launch      Embedded    Maturation
```

---

## Detailed Milestone Breakdown

### Phase 0: Proof of Concept
- **Sub-phase 0A (Current)**:
  - *Objective*: Official repository initialization under KitiLab, environment inspection, architectural specifications, ADR foundation, and community governance.
  - *Deliverables*: Official `KitiLab/WON` repository, complete `docs/` technical suite, initial ADRs, `AGENTS.md`.
  - *Acceptance Criteria*: Repository clean, public, verified; zero unverified performance claims; complete documentation alignment.
- **Sub-phase 0B**:
  - *Objective*: Implement a minimal end-to-end vertical slice proving parser feasibility, C header binding (`zlib`), static executable generation, and an automated AI error-repair loop.
  - *Deliverables*: Minimal prototype parser, zlib header binding generator, C codegen backend, benchmark harness vs C/Go, AI self-repair test.
  - *Acceptance Criteria*: Statically linked executable compiles and decompresses a buffer; identical zlib workload measured against GCC -O3 and Go; automated agent repairs a structured syntax error using JSON compiler diagnostics.

### Phase 1: Language Foundations & Formal Specification
- **Sub-phase 1A (Language Specification Initial Draft)**:
  - *Objective*: Transform the product vision into a formal, rigorous, internally consistent language specification suite ([docs/language-spec/](language-spec/README.md)).
  - *Deliverables*: Formal EBNF grammar, Type System, Ownership-Lite & Borrowing, Structured Concurrency, Error Handling, C Interoperability, Self-Hosting & Multi-Stage Bootstrap Pipeline, Typed Intermediate Representation (TIR) Architecture, Specification Test Fixtures, ADR-007 through ADR-010, and Reconciliation Audit.
  - *Status*: `SPECIFIED` (Under Architectural Review).
- **Sub-phase 1A.1 (Specification Integrity Review & Semantic Closure)**:
  - *Objective*: Remediate formal grammar gaps, establish mathematical soundness models for reference provenance ($\text{Prov}(e)$), formalize 3-tier string model, integer overflow semantics, declarative C sidecar contracts (`.wonbind`), and provide 100% EBNF traceability across all 20 canonical examples.
  - *Deliverables*: Comprehensive closure log ([docs/language-spec/phase-1a.1-semantic-closure.md](language-spec/phase-1a.1-semantic-closure.md)), updated specification files, and verified traceability matrix.
  - *Status*: `SPECIFIED` (Completed & Reconciled).
- **Sub-phase 1B (Canonical Lexer & Parser Implementation)**:
  - *Objective*: Implement the formal indentation-based lexer (`INDENT`/`DEDENT` off-side rule), recursive-descent/Pratt parser, and span-mapped AST data structures in the bootstrap compiler (`wonc0`).
  - *Deliverables*: Upgraded `wonc0` lexer/parser, canonical AST, migrated examples/benchmarks/repair tests, and automated syntax test suites verifying valid/invalid fixtures in `tests/language-spec/` and all 20 canonical examples.
  - *Status*: `IMPLEMENTED` (Canonical Frontend Verified; Semantic & TIR Passes Remain Phase 2).

---

## 3. Implementation Dependency Roadmap

The implementation roadmap adheres to strict technical dependency ordering across three sequential layers:

```
┌────────────────────────────────────────────────────────────────────────┐
│                      Layer 1: Foundational Core                         │
│ • Lexer with synthetic INDENT/DEDENT off-side rule                     │
│ • Recursive-descent parser and exact source-span AST                   │
│ • Symbol tables, multi-pass name resolution, module layout             │
│ • Bidirectional local type inference & trait constraint solver         │
│ • Ownership-lite borrow checking (move analysis, alias XOR mutability) │
│ • Typed Intermediate Representation (TIR) builder & basic blocks       │
│ • C11 code generation backend (C11Emitter)                             │
│ • Direct C header ingestion (#import) with composite fingerprint cache  │
└───────────────────────────────────┬────────────────────────────────────┘
                                    │ Unlocks
                                    ▼
┌────────────────────────────────────────────────────────────────────────┐
│             Layer 2: Prerequisites for Self-Hosting (Stage 1)          │
│ • Dynamic resizable arrays (Vec[T]) and owned strings (String, &str)   │
│ • Associative symbol maps (HashMap[K, V])                              │
│ • Algebraic data types (structs, enums, match pattern destructuring)  │
│ • File I/O (reading source code, writing generated artifacts)          │
│ • Process spawning (invoking GCC/Clang/LD) and subprocess execution    │
│ • Structured JSON diagnostics protocol and error reporting             │
│ • Multi-file package compilation and module organization               │
│ • Self-hosted compiler implementation in WON (wonc1)                   │
└───────────────────────────────────┬────────────────────────────────────┘
                                    │ Unlocks
                                    ▼
┌────────────────────────────────────────────────────────────────────────┐
│             Layer 3: Advanced Language & Ecosystem Capabilities        │
│ • Structured concurrency runtime (scope, spawn, work-stealing pool)    │
│ • OS process sandboxing (Linux Landlock/seccomp, macOS Seatbelt)       │
│ • Integrated LLVM / QBE direct machine code backends                   │
│ • Automated AI coding-agent repair and introspection APIs              │
│ • Cross-compilation toolchains and package distribution registry       │
└────────────────────────────────────────────────────────────────────────┘
```

### Phase 2: Core Compiler & Ownership-Lite
- **Sub-phase 2A (Core Semantic Analysis & Type System)**:
  - *Objective*: Implement canonical interned type representation, two-pass hierarchical symbol resolution, bidirectional local type inference, struct/enum/method semantics, `match` exhaustiveness checking, `Option`/`Result`/`?` propagation, UTF-8 validation (`WON-LEX-004`), and the backend-decoupled `TypedProgram` boundary (`WON-GEN-002`).
  - *Deliverables*: `internal/types`, `internal/symbols`, upgraded `internal/checker`, [phase-2a-typed-semantic-model.md](compiler/phase-2a-typed-semantic-model.md), [phase-2a-semantic-analysis.md](compiler/phase-2a-semantic-analysis.md), Go fuzz suite, and automated Phase 2A semantic fixture suite.
  - *Status*: `IMPLEMENTED` (Verified in CI).
- **Sub-phase 2A.1 (Semantic Correctness Hardening)**:
  - *Objective*: Harden full-width `math/big.Int` integer literals (`i8..i128`, `u8..u128`, `isize`/`usize`), enforce `unsafe:` boundaries on raw-pointer dereferencing (`WON-SEC-002`), unify signature-first single-pass method checking, and replace bidirectional `CanAssign` hacks with strict `CommonType` type joins.
  - *Deliverables*: Arbitrary-precision literal AST/lexer/types validation, [phase-2a.1-correctness-hardening.md](compiler/phase-2a.1-correctness-hardening.md), and exhaustive regression & fuzz suites.
  - *Status*: `IMPLEMENTED` (Verified in CI).
- **Sub-phase 2A.2 / 2A.2.1 (C11 Backend Capability Contract, Numeric Lowering & Unit Return Closure)**:
  - *Objective*: Enforce fail-closed WON-to-C11 type mapping (`MapTypeToC`), complete pre-codegen `WON-GEN-002` capability gating, emit typed `<stdint.h>` integer constants (`INT64_MIN`, `UINT64_C`, etc.) from `TypedProgram`, support `return unit_call()`, and uphold strict ISO C11 hosted `main` ABI (`i32` and `unit` wrapper).
  - *Deliverables*: [phase-2a.2-backend-capability-matrix.md](compiler/phase-2a.2-backend-capability-matrix.md), `internal/checker/backend_caps.go`, hardened `internal/codegen`, and GCC/Clang `-pedantic-errors -Werror` validation suites.
  - *Status*: `IMPLEMENTED` (Verified in CI).
- **Sub-phase 2B (Ownership-Lite CFG & Borrow Checker)**:
  - **2B.0 / 2B.0.1 (Ownership Architecture & Design Closure)**: Closed design for Ownership-CFG (`Place`, `Loan`, NLL region liveness, `@derive(Copy)` policy, `Static` literal provenance without `'a`/`'static` syntax, Strategy B candidate-origin return provenance, deterministic left-to-right method receiver borrowing, `WON-MEM-001`..`011` matrix, and Drop elaboration contract).
    - *Deliverables*: [phase-2b.0-ownership-architecture.md](compiler/phase-2b.0-ownership-architecture.md), [ownership-and-borrowing.md](language-spec/ownership-and-borrowing.md), [ADR-011](decisions/ADR-011-ownership-and-borrow-checking-semantics.md) (`ACCEPTED`), [OWNER-APPROVAL-ADR-011-2026-11-25.md](decisions/OWNER-APPROVAL-ADR-011-2026-11-25.md).
    - *Status*: `IMPLEMENTED` (Governance & Design Ratified Nov 25, 2026).
  - **2B.1 / 2B.1.1 / 2B.1.2 (Ownership CFG, `@derive(Copy)`, Uninitialized `let`/`var`, Move/Init & Match Pattern Closure)**:
    - *Objective*: Implement `@derive(Copy)` & uninitialized simple `let`/`var` extensions, `internal/cfg` (`Place`, `Projection`, `BasicBlock`), definite-initialization, move, reinitialization, non-`Drop` partial-move, and loop fixed-point analysis (`WON-MEM-001`, `008`, `010`, `011`), Phase 2B.1.1 fail-closed hardening (`WON-INT-001`, unbounded lazy field tracking, `OwnershipChecked` codegen gate, AST-to-CFG exhaustiveness), and Phase 2B.1.2 match pattern ownership closure (borrow event preservation in mixed aggregates, `OpCopy` on `Copy` pattern bindings, and `WON-SEM-010` conservative guards on mixed opaque aggregates and guarded non-`Copy` consuming arms).
    - *Deliverables*: `internal/cfg`, `internal/borrow`, [phase-2b.1.1-cfg-soundness-closure.md](compiler/phase-2b.1.1-cfg-soundness-closure.md), [phase-2b.1.2-match-pattern-ownership-closure.md](compiler/phase-2b.1.2-match-pattern-ownership-closure.md), `@derive(Copy)` & uninit `let`/`var` in lexer/parser/types/checker/codegen, fuzz + CLI C11 tests.
    - *Status*: `IMPLEMENTED` (Verified in official CI run `45808397443`).
  - **2B.2 / 2B.2.1 / 2B.2.2 / 2B.2.2.1 (Borrow Checking, NLL Regions, Provenance, Authority & Invariant Closure)**:
    - *Objective*: Enforce shared/exclusive XOR loan conflicts (`WON-MEM-004`/`005`/`006`), disjoint field/const-index splitting, reborrowing parent/child freezing & shared->mut prevention, NLL backward region liveness, deterministic left-to-right method borrowing, canonical `self` method indexing, Strategy B candidate-origin & per-field aggregate provenance via Tarjan SCC fixed point, local escape (`WON-MEM-003`), opaque boundary rejection (`WON-MEM-002`), and fail-closed `AccessAuthority` / mandatory `LoanInfo.Type` & `FuncSymID` / `ParamPaths` / `FromRawPtr` metadata closure (`WON-INT-001`).
    - *Deliverables*: `internal/borrow/{loans,liveness,provenance,authority}.go`, `internal/symbols/symbol.go`, [phase-2b.2-borrow-checker-nll-provenance.md](compiler/phase-2b.2-borrow-checker-nll-provenance.md), [phase-2b.2.1-mutability-and-provenance-closure.md](compiler/phase-2b.2.1-mutability-and-provenance-closure.md), [phase-2b.2.2-authority-and-invariant-closure.md](compiler/phase-2b.2.2-authority-and-invariant-closure.md), unit, CLI, and fuzz suites.
    - *Status*: `IMPLEMENTED` (Phase 2B.2 verified at `9d2cda4` / `45814423072`; Phase 2B.2.1 verified at `7d6b27b` / `45822885882`; Phase 2B.2.2 verified at `6ea286a` / `45827181201`; Phase 2B.2.2.1 closure implemented and verified).
  - **2B.3 / 2B.3.1 / 2B.3.2 (Drop Elaboration, Resource Lifecycle & FFI Ownership Contract Closure)**:
    - *Objective*: Structural `NeedsDrop` / `DropGlue` classification, immutable CFG cloning with `OpDrop` / `OpCondDrop` / `OpFFITransfer`, reverse-declaration LIFO cleanup, minimal stack `DropFlag` synthesis, early-return / loop / `?` & partial aggregate cleanup, reassignment replacement, partial-move struct cleanup + `WON-MEM-007` custom-Drop guard, fail-closed post-elaboration verification (`WON-INT-001`), `DropElaborated` CLI/codegen gate, and unified CFG-wide FFI ownership transfer / `@borrow` / `@borrow(mut)` / `BorrowsParam` / `Copy` raw-pointer alias, schema-version (`"1.0"`), & header-identity validation (`FFIContractCatalog`).
    - *Deliverables*: `internal/drop/{classify,ir,elaborate,verify,ffi}.go`, `internal/borrow/ffi.go`, `internal/bindgen/contracts.go`, [phase-2b.3-drop-elaboration.md](compiler/phase-2b.3-drop-elaboration.md), unit, snapshot, invariant, FFI closure, and fuzz suites (`FuzzDropElaboration`, `FuzzFFIContractJSON`, `FuzzFFIOwnership`).
    - *Status*: `IMPLEMENTED` (Stage A `8b589ef` / `45854658422`, Stage B `9c3a011` / `45856890050`, Stage C `56bf279` / `45858004339`, hardened in Phase 2B.3.1 & Phase 2B.3.2; Phase 2C C11/TIR lowering and user `impl Drop` remain `SPECIFIED`/`PLANNED`).
- **Sub-phase 2C (Typed Intermediate Representation & Expanded C11 Backend)**:
  - **2C.0 (Backend-Neutral TIR Foundation, Verified CFG Lowering & Structural Verifier)**:
    - *Objective*: Establish `internal/tir` (backend-neutral `TypeTable`, `Place`/`Projection`, explicit compute/ownership/call/Drop instructions, `TermBranchIf`/`TermSwitch`/`TermReturn`/`TermUnreachable` terminators, deterministic `Dump()`, independent `Verify()`), deterministic `TypedProgram + DropElaboratedProgram -> TIR` lowering (`internal/tir/lower`) via non-destructive CFG bridge metadata, and `wonc check` / `--dump-tir` integration while preserving `WON-GEN-002`.
    - *Deliverables*: `internal/tir/{ir,types,place,dump,verify}.go`, `internal/tir/lower/{lower,types}.go`, `internal/cfg/bridge.go`, [phase-2c.0-tir-foundation.md](compiler/phase-2c.0-tir-foundation.md), CLI, mutation, and fuzz suites (`FuzzTIRVerifyAndDump`, `FuzzFrontendToTIR`).
    - *Status*: `IMPLEMENTED` (Verified locally and via CLI checks; C11 TIR backend emission deferred to 2C.1).
  - **2C.1 / 2C.1.1 (TIR-Driven C11 Codegen, Initial Native Drop Execution & Return Completeness)**:
    - *Objective*: Route `wonc build` / `wonc build --emit-c` strictly through verified TIR (`internal/codegen/c11`), enforce TIR-native `WON-GEN-002` capability gating, reject missing non-`unit` `TermReturn` operands across TIR/C11 (`WON-INT-001`), execute native `OpDrop`/`OpCondDrop`/`DropFlag` cleanup for contract-validated opaque foreign resources (`GlueForeignResource`), and mark legacy AST `internal/codegen` reference-only for differential testing.
    - *Deliverables*: `internal/codegen/c11/{target,types,capabilities,emitter}.go`, [phase-2c.1-tir-c11-backend.md](compiler/phase-2c.1-tir-c11-backend.md), differential, GCC/Clang strict C11 resource-counter, CLI, and fuzz (`FuzzC11Emitter`) suites.
    - *Status*: `IMPLEMENTED` (Verified for C11 subset, return completeness, & opaque foreign resource Drop; `String` allocator contract, user `struct`/`enum`/`match`/`?`/`for` layout lowering, and monomorphization remain `SPECIFIED`/`PLANNED` under `WON-GEN-002`).
  - **2C.2.0 (Native `String` & Aggregate Representation Specification)**:
    - *Objective*: Specify language-level vs target-ABI semantics, 24-byte `{ptr, len, cap}` `String`, 16-byte `{ptr, len}` `&str`, allocator shim/OOM policy, struct L2 (`descending alignment + decl tie-break`) / tuple / array / tagged-enum (8/16/32/64-bit tags) / `Option`/`Result` layouts, ISO C11 ZST rules, active-variant & `?` partial cleanup, and generic TIR vs `TargetLayout` boundaries prior to codegen implementation.
    - *Deliverables*: [phase-2c.2-native-layout-and-resource-representation.md](compiler/phase-2c.2-native-layout-and-resource-representation.md), [ADR-012](decisions/ADR-012-native-string-aggregate-layout-and-allocator.md) (`ACCEPTED`), [OWNER-APPROVAL-ADR-012-2026-11-28.md](decisions/OWNER-APPROVAL-ADR-012-2026-11-28.md).
    - *Status*: `IMPLEMENTED` (Design specification & ADR-012 ratified Nov 28, 2026).
  - **2C.2.1 (Native Aggregate Layout & Execution Foundation)**:
    - *Objective*: Backend `TargetLayout` (LP64 offsets/ZST rules), pure value structs, tuples, enums, `Option`, `Result`, `OpAggregateConstruct`, `OpExtract`, `TermSwitch` (`match`/`?`), 16-byte `&str` views, and byte-exact string output.
    - *Status*: `IMPLEMENTED` (Verified in Phase 2C.2.1 and 2C.2.1.1).
  - **2C.2.2 (Owned String Runtime, Allocation, Reallocation & Native Drop)**:
    - *Objective*: Implement 24-byte `_won_string_t` `{ptr, len, cap}` descriptor, non-null static empty sentinel `_won_empty_bytes`, checked libc-backed allocator shims (`_won_alloc`, `_won_realloc(ptr, old_cap, new_cap)`, `_won_free`), 2x geometric growth, String operations (`String::from`, `.len()`, `.capacity()`, `.is_empty()`, `.push_str()`, `.as_ptr()`, `.as_mut_ptr()`, `.as_str()`, interpolation), native `GlueString` Drop, and nested composite recursive cleanup.
    - *Deliverables*: `internal/codegen/c11/{types,capabilities,emitter}.go`, `internal/tir/ir.go`, `internal/cfg/builder.go`, `string_runtime_test.go`, `string_lifecycle_test.go`, fuzz suite `FuzzStringLifecycleAndReallocation`.
    - *Status*: `IMPLEMENTED` (Verified under strict ISO C11 GCC & Clang with ASan/UBSan clean execution).
  - **2C.3.0 (Read-Only Borrowed Dynamic Slices, Borrowed Views & Native Iteration)**:
    - *Objective*: Implement the read-only dynamic slice `&[T]` as a 16-byte fat pointer `{ const T* ptr; size_t len; }` with zero-copy views over fixed-size arrays (`arr.as_slice()`, `&arr` unsize coercion), runtime length, compile-time rejection of statically provable out-of-bounds accesses (`WON-TYP-008`), runtime bounds-checked indexing and subslicing reusing the established `_won_chk_idx_s` / `_won_chk_slice_range` boundary-failure mechanism, explicit induction-variable iteration with `break`/`continue`, and CFG ownership/borrow validation of slice lifetimes.
    - *Deliverables*: [phase-2c.3-dynamic-slices-and-native-iteration.md](compiler/phase-2c.3-dynamic-slices-and-native-iteration.md), [slice-abi.md](design/slice-abi.md) (owner-approved D1–D6), `internal/checker/slice_static.go`, `internal/tir/place.go` (`ProjSubslice`), `internal/tir/verify.go`, `internal/codegen/c11/{types,layout,emitter,capabilities}.go`, and the frontend / TIR / native-execution / CLI / fuzz slice suites.
    - *Status*: `IMPLEMENTED` (Verified under strict ISO C11 GCC & Clang with ASan/UBSan clean execution; mutable slices, slice params/returns, slice FFI, slice comparison and range-expression iteration remain fail-closed under `WON-GEN-002`).
  - **2C.3.0.1 (Slice Verification Hardening)**:
    - *Objective*: Harden the slice verification design without altering slice semantics — genuine stdout **and** exit-status assertions for every native execution under both GCC and Clang; independent GCC and Clang ASan/UBSan suites that can no longer substitute for one another; inclusive-range native execution coverage; runtime bounds failures asserted via the real process wait status (`SIGABRT` plus exact diagnostic text); and a focused zero-copy regression proving that slice-view creation performs no allocation, preserves the backing-storage pointer and length, and introduces no hidden element copy.
    - *Deliverables*: `internal/codegen/c11/slice_exec_test.go`, `internal/codegen/c11/slice_sanitizer_test.go`, `internal/codegen/c11/slice_zero_copy_test.go`, `.github/workflows/ci.yml` (required C toolchain and sanitizer-runtime provisioning, `WON_REQUIRE_SANITIZERS=1`).
    - *Status*: `IMPLEMENTED` (No language semantics or supported feature set changed; all pre-existing fail-closed capabilities preserved).
  - **2C.3.0.2 (Canonical Empty Slice & Zero-Sized Element Safety Closure)**:
    - *Objective*: Close two representation defects without changing slice semantics — (a) empty sub-range views now use the D2 canonical `{NULL, 0}` form, decided from the validated **result** length instead of the source slice length, with range validation always preceding pointer arithmetic and no pointer arithmetic at all for an empty result; (b) zero-sized element slices no longer produce a non-zero-length view with a NULL pointer that indexing then dereferences — the data pointer is always `NULL`, the logical length is preserved, element access degrades to the established zero-sized dummy, and bounds validation is retained.
    - *Deliverables*: `internal/codegen/c11/emitter.go` (`emitSliceView`, element extraction, `placeCExpr`), `internal/codegen/c11/slice_empty_test.go`, `internal/codegen/c11/slice_zst_test.go`, `internal/codegen/c11/slice_zst_fuzz_test.go`, `docs/design/slice-abi.md` (D2 canonical form, D2.2 zero-sized element types).
    - *Status*: `IMPLEMENTED` (Option A — correct zero-sized slice semantics implemented rather than gated; no new public ABI introduced; all pre-existing fail-closed capabilities preserved).
  - **2C.3.0.3 (ZST Layout Error Propagation, D2.2 Approval & macOS Test Reconciliation)**:
    - *Objective*: Propagate `sliceElementIsZST` layout errors fail-closed, ratify `OWNER-APPROVAL-SLICE-D2.2-2026-12-07.md`, and harden macOS compiler/sanitizer test detection without weakening Linux CI.
    - *Status*: `IMPLEMENTED` (Verified in Linux CI `47814888524`).
  - **2C.4.1–2C.4.4 (Slice Function APIs & Lifetime-Safe Composition)**:
    - *Objective*: Enable internal read-only borrowed slice parameters and return values (`_won_slc_<id>_t` passed/returned by value) with CFG contextual `&[T; N] -> &[T]` coercion, ADR-011 Strategy B candidate-origin-set provenance, call-site origin substitution, NLL root-carrier liveness for projected/indexed places, and native GCC/Clang ASan+UBSan+LSan verification.
    - *Deliverables*: [phase-2c.4-slice-function-apis.md](design/phase-2c.4-slice-function-apis.md) (D1–D6 approved), `internal/borrow/{liveness.go,slice_provenance_test.go}`, `internal/cfg/{builder.go,slice_coercion_test.go}`, `internal/checker/backend_caps.go`, `internal/codegen/c11/{types.go,capabilities.go,slice_param_test.go,slice_return_test.go}`, `tests/slice_cli_test.go`.
    - *Status*: `IMPLEMENTED` (Verified in Linux CI `47820074996` with `WON_REQUIRE_SANITIZERS=1`; `&mut [T]`, slice FFI, and aggregate-containing-slice returns remain fail-closed).
- **Separate Future Milestone — General Trait Solver & Structured Concurrency Safety (`scope` / `Send` / `Sync`)**:
  - *Objective*: User `trait` coherence, generic `Copy` conditional bounds, user `impl Drop`, `?` `From`/`Into` conversion (`WON-ERR-002`), auto-traits `Send`/`Sync`, and structured-concurrency task capture enforcement (`WON-CON-001`, Phase 3).
  - *Status*: `PLANNED` (Explicitly separated from Phase 2B core borrow checker).
- **Acceptance Criteria**: Memory safety invariants enforced at compile time; zero use-after-free and double-free in safe test cases; C code compiles cleanly under GCC and Clang with zero warnings (`-Wall -Wextra -Werror`).

### Phase 3: Toolchain & AI Agent Integration
- **Objective**: Build the unified CLI driver (`won`) and machine-readable AI agent communication layer.
- **Deliverables**:
  - CLI commands: `won build`, `won run`, `won test`, `won check`, `won inspect`.
  - Machine-readable `--format=json` compiler diagnostics.
  - `--explain` and `--suggest-fix` agent interfaces.
  - Automated `AGENTS.md` synchronization tool reflecting current compiler capabilities.
- **Acceptance Criteria**: External AI agents can compile, inspect types, receive diagnostic payloads, and iteratively correct code without human intervention.

### Phase 4: Security, Fuzzing & Static Validation
- **Objective**: Harden the compiler, runtime, and standard library against memory safety regressions and security vulnerabilities.
- **Deliverables**:
  - Continuous libFuzzer and AFL++ integration for parser and compiler front-end.
  - Compile-time capability tracking (I/O, network, memory allocations).
  - Memory sanitizer (ASan, MSan, TSan) verification in CI.
- **Acceptance Criteria**: Zero unresolved crashes or memory leaks across 100M+ fuzzing iterations; 100% of safe-mode test cases pass AddressSanitizer with zero errors.
- **Status**: `IMPLEMENTED` (core Phase 4 deliverables verified in [Phase 4 Acceptance Report](phase-4/acceptance-report.md); continuous 100M+ cloud fuzzing campaign `PLANNED`).

### Phase 5: Version 1.0 Public Release
- **Objective**: Finalize syntax stability, complete core standard library, package official distribution binaries, and publish public benchmark suite.
- **Deliverables**:
  - Stabilized v1.0 language specification.
  - Core standard library (`std::core`, `std::io`, `std::collections`, `std::sync`).
  - Single-binary distribution for Linux (x86_64, aarch64), macOS (Apple Silicon, Intel), and Windows.
  - Public reproducible benchmark repository and dashboard.
- **Acceptance Criteria**: Production language stability guarantee; benchmark results independently verifiable by third parties.
- **Status**: `IMPLEMENTED` ([v1.0.0 Release Notes](phase-5/v1.0-release-notes.md), [Stability Guarantee](phase-5/v1.0-stability-guarantee.md), [Public Benchmarks](performance/V1.0-BENCHMARKS.md); Linux aarch64 & Windows CI release builds `PLANNED`).

### Phase 6: Embedded Python Integration
- **Objective**: Integrate zero-cost native CPython C-API embedding directly into WON programs.
- **Deliverables**:
  - Direct compilation against CPython headers without inter-process communication.
  - Seamless data type conversion between WON primitives and Python PyObject pointers.
  - High-performance native bindings for AI/ML libraries (e.g. PyTorch, NumPy).
- **Acceptance Criteria**: WON programs can instantiate embedded Python runtimes, execute code, and exchange high-dimensional arrays with zero serialization copy overhead.
- **Status**: `IMPLEMENTED` ([Phase 6 Acceptance Report](phase-6/acceptance-report.md); high-level typed PyTorch/NumPy tensor wrapper crates `PLANNED` for Phase 7).

### Phase 7: Long-Term Ecosystem & Alternative Backends
- **Objective**: Expand compiler backend architecture to support dedicated code generation and grow language tooling.
- **Deliverables**:
  - Dedicated direct LLVM or QBE code generation backend options alongside the C backend.
  - Package manager and dependency resolution engine.
  - Official Language Server Protocol (LSP) server for editors.
- **Acceptance Criteria**: Native LLVM/QBE backend emitters operational alongside C11; sparse package registry (`won publish`/`won add@semver`/`won update`), SIMD tensor kernels, and LSP v3.0 + VS Code extension verified.
- **Status**: `IMPLEMENTED` (`v3.0.0`, verified by `tests/golden/v3_0_phase7/` and 8-gate CI).

### Post-v1.0 Desirability & Adoption Plan (`v1.1` → `v2.0`)
- See [Post-v1.0 Desirability & Adoption Roadmap](roadmap/POST-V1-ROADMAP.md) for the milestone-by-milestone execution plan covering developer ergonomics (`v1.1`), monomorphized generics (`v1.2`), batteries-included stdlib & C bindings (`v1.3`), native `won` CLI & live `won query` (`v1.4`), multi-language benchmarks & platforms (`v1.5`), and package ecosystem / WON Bridge (`v2.0`).
