<div align="center">

# WON

**An independent, high-performance compiled programming language with ownership-lite memory safety, native execution, universal C interoperability and an AI-native compiler.**

*Developed by KitiLab*

---

[![Project Status](https://img.shields.io/badge/status-Phase%202C.2%20%28Owned%20String%20%26%20Native%20Layouts%29-brightgreen.svg)](#4-current-development-status)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
[![Organization](https://img.shields.io/badge/org-KitiLab-black.svg)](https://github.com/KitiLab)

</div>

---

## 1. Project Identity & Positioning

> **"One tool. One file. Any C library. Built for AI agents."**

WON is an independent programming language created to unite systems-level performance with modern ergonomics, frictionless C library integration, and native support for automated AI coding agents.

WON is **not** a wrapper around an existing runtime. It is designed from first principles with its own grammar, compiler pipeline, type system, intermediate representation, runtime, standard library, and developer tooling.

---

## 2. The Five Engineering Pillars

### A. Performance (Non-Negotiable)
- **Target**: Competitive with optimized native C across standard production workloads.
- **Architecture**: Ahead-of-Time (AOT) compilation to native machine code via an optimized C generation pipeline and native toolchains (GCC / Clang).
- **Zero Overhead**: No garbage collection pauses, no Global Interpreter Lock (GIL), deterministic memory layouts, and predictable cache-friendly data structures.
- **Empirical Rigor**: Transparent, public, reproducible benchmarks run under identical hardware and compiler optimization levels.

### B. Ownership-Lite Memory Safety
- **Core Model**: Compile-time move and borrow semantics without Rust-style lifetime annotations (`'a`).
- **Safety Boundaries**: Thread safety enforced in safe code; explicit `unsafe:` blocks for raw pointer manipulation and low-level FFI.
- **Explicit Shared Ownership**: Ergonomic shared types for dynamic graph topologies without hidden runtime tracing.

### C. Universal C Interoperability
- **Header Parsing**: Direct compilation against existing C headers (`zlib.h`, `sqlite3.h`, `curl.h`, etc.).
- **Zero-Friction Bindings**: Automated type and function signature translation, eliminating manual binding boilerplate.
- **Future Integration**: Planned native embedding of CPython runtime via C API without inter-process overhead.

### D. AI-Native Toolchain
- **Machine-Readable Diagnostics**: First-class JSON output for errors, type queries, and symbol resolution.
- **Self-Repair Protocol**: Interactive `--explain` and `--suggest-fix` commands designed for automated coding agents.
- **Vendor Independence**: Provider-neutral JSON-RPC / CLI protocol compatible with any LLM or IDE orchestrator.
- **Embedded Agent Rules**: Automated `AGENTS.md` synchronization reflecting compiler versions and language rules.

### E. Single-File Static Deployment
- **Portability**: Native compilation to standalone, statically linked binaries.
- **Minimal Dependencies**: Zero external runtime requirements for deployed executables.

---

## 3. Planned Compiler Architecture

```
                 WON Source File (.won)
                           │
                           ▼
                 Lexer & Parsing Subsystem
                           │  AST (Abstract Syntax Tree)
                           ▼
               Type Checking & Inference Engine
                           │  TIR (Typed Intermediate Representation)
                           ▼
                  TIR Optimization Passes
                           │  Optimized TIR
                           ▼
                 C Code Generation Backend
                           │  Generated Standard C Source
                           ▼
                 Clang / GCC Native Compiler
                           │  Machine Code
                           ▼
               Statically Linked Native Binary
```

The initial backend generates standard C code, harnessing decades of mature optimization passes within GCC and Clang while establishing rapid validation of language semantics. Future phases will evaluate dedicated intermediate backends (such as LLVM or QBE).

---

## 4. Current Development Status

> [!NOTE]
> > **WON is in Phase 2 (Core Compiler). Phase 0B/0B.2, Phase 1A/1A.1–1A.2, Phase 1B Canonical Frontend, Phase 2A–2A.2.1 Semantic & C11 Subset Contract, Phase 2B.1–2B.3.2 (Ownership CFG, `@derive(Copy)`, Uninitialized `let`/`var`, Move Analysis, Non-Lexical Lifetimes, Reference Mutability/Provenance, Drop Elaboration & Validated FFI Ownership Contracts), Phase 2C.0 (Backend-Neutral TIR Model, Verified Frontend/Drop Lowering & Structural IR Verifier), Phase 2C.1 (TIR-Driven ISO C11 Backend & Validated Opaque Foreign Resource Native Drop Execution), Phase 2C.2.0–2C.2.1 (Native Aggregate Layout, L2 Descending Alignment, Tagged Enums, Option/Result, Try `?`, and Match Lowering), Phase 2C.2.2 (Owned String Runtime, Checked Allocator Wrappers, Geometric Growth, and Native `GlueString` Drop), and Phase 2C.3.0 (Read-Only Borrowed Dynamic Slices `&[T]`: Zero-Copy Views, Bounds-Safe Indexing, Subslicing, and Native Iteration) are `IMPLEMENTED`.**
>
> The bootstrap compiler (`wonc0` under `compiler/poc/`) now implements strict UTF-8 validation (`WON-LEX-004`), the canonical Python-inspired indentation lexer (`INDENT`/`DEDENT`/`NEWLINE` off-side rule), recursive-descent/Pratt parser (Draft 0.1 EBNF + `@derive(Copy)` + uninit `let`/`var`), canonical interned type system (`internal/types`), hierarchical two-pass symbol table (`internal/symbols`), bidirectional type checker (`internal/checker`), place-based Ownership CFG, definite-init/move DFA, NLL borrow checker, Tarjan SCC per-field & candidate reference provenance (`internal/cfg`, `internal/borrow`), deterministic Drop Elaboration & FFI ownership contract lifecycle (`internal/drop`, `internal/bindgen`), backend-neutral TIR representation, verified lowering & independent verifier (`internal/tir`, `internal/tir/lower`), pure TIR-driven strict ISO C11 codegen & runtime FFI resource cleanup (`internal/codegen/c11`), C header ingestion, and autonomous AI coding-agent repair (`let` -> `var`).
>
> *Note on Scope Boundary*: `wonc check` validates the complete Phase 2A semantic surface, Phase 2B.1–2B.3.2 ownership/move/borrow/NLL/Drop/FFI invariants, and Phase 2C.0 TIR lowering + structural verification (inspectable via `--dump-tir`). `wonc build` enforces `TypedProgram.OwnershipChecked == true && TypedProgram.DropElaborated == true`, lowers to verified TIR (`lower.LowerProgram`), runs the TIR-native `WON-GEN-002` capability validator, and emits strict ISO C11 via `internal/codegen/c11` (supporting C11 primitives, fixed local stack buffers, foreign C calls, native composite aggregates, owned `String` allocation/drop, string interpolation, and deterministic `DropFlag` / recursive aggregate cleanup). Read-only borrowed dynamic slices (`&[T]`, Phase 2C.3.0) are supported for local bindings: zero-copy views over fixed-size arrays (`arr.as_slice()`, `&arr` unsize coercion), runtime length, bounds-safe indexing, subslicing, and iteration. Mutable slices (`&mut [T]`), slice-typed function parameters/returns, slice FFI, slice comparison, generic monomorphization, user `impl Drop` trait dispatch, `@repr(C)` / `@repr(packed)` (`SPECIFIED`), `.wonbind` textual parser syntax (`SPECIFIED`), and concurrency runtimes (Phase 3) remain `SPECIFIED`/`PLANNED` and stay fail-closed via `WON-GEN-002`.
>
> *Note on Static Linking*: Standalone static binary generation remains classified as `BLOCKED (Environment)` on this host due to missing system development archives (`libc.a`, `libz.a`). Dynamic native builds link against `/lib64/libz.so.1` and pass 100% of functional gates.

### Working CLI Commands (`wonc`)

```bash
# Build the bootstrap compiler
cd compiler/poc && go build -o bin/wonc ./cmd/wonc

# Parse canonical WON syntax (lexical + AST only)
./bin/wonc parse ../../tests/language-spec/valid/types/struct_and_enum.won

# Check syntax and full Phase 2A semantics (with terminal or JSON output)
./bin/wonc check ../../examples/zlib_compression.won
./bin/wonc check ../../tests/language-spec/valid/types/struct_and_enum.won
./bin/wonc check --format=json ../../tests/language-spec/invalid/patterns/non_exhaustive_match.won

# Generate bindings directly from /usr/include/zlib.h
./bin/wonc bindings zlib

# Compile to native executable and execute (with optional --lto)
./bin/wonc build -o zlib_demo ../../examples/zlib_compression.won
./zlib_demo
```

### Feature & Component Status Summary

| Subsystem / Feature | Current Status | Specification Reference |
| :--- | :--- | :--- |
| Repository Architecture & Governance | `IMPLEMENTED` | [AGENTS.md](AGENTS.md), [GOVERNANCE.md](GOVERNANCE.md) |
| Architecture Decision Records (ADRs 001–010) | `ACCEPTED` | [docs/decisions/](docs/decisions/) |
| Ownership-Lite Architecture Decision (ADR-011) | `ACCEPTED` (Authorizes Phase 2B.1) | [ADR-011](docs/decisions/ADR-011-ownership-and-borrow-checking-semantics.md), [Approval Record](docs/decisions/OWNER-APPROVAL-ADR-011-2026-11-25.md) |
| Native String & Aggregate Layout Decision (ADR-012) | `ACCEPTED` (Authorizes Phase 2C.2) | [ADR-012](docs/decisions/ADR-012-native-string-aggregate-layout-and-allocator.md), [Approval Record](docs/decisions/OWNER-APPROVAL-ADR-012-2026-11-28.md) |
| Language Specification (Draft 0.1) | `SPECIFIED` | [docs/language-spec/](docs/language-spec/README.md) |
| Canonical Lexer (UTF-8 + Indentation EBNF) & Parser | `IMPLEMENTED` | [docs/language-spec/syntax-and-grammar.md](docs/language-spec/syntax-and-grammar.md) |
| Core Semantic Analysis & Type System (Phase 2A / 2A.1) | `IMPLEMENTED` | [docs/compiler/phase-2a-semantic-analysis.md](docs/compiler/phase-2a-semantic-analysis.md), [docs/compiler/phase-2a.1-correctness-hardening.md](docs/compiler/phase-2a.1-correctness-hardening.md) |
| Traits / Generic Monomorphization Solver | `SPECIFIED` (Phase 2B/2C) | [docs/language-spec/type-system.md](docs/language-spec/type-system.md) |
| Ownership-Lite Analysis (CFG, Move, NLL Borrow, Mutability, Authority, Provenance, Drop Elaboration & FFI Contracts — Phase 2B.1–2B.3) | `IMPLEMENTED` (TIR/C11 Drop execution `IMPLEMENTED` in Phase 2C.1–2C.2.2) | [Phase 2B.0 Architecture](docs/compiler/phase-2b.0-ownership-architecture.md), [Phase 2B.2 Borrow/NLL/Prov](docs/compiler/phase-2b.2-borrow-checker-nll-provenance.md), [Phase 2B.2.1 Closure](docs/compiler/phase-2b.2.1-mutability-and-provenance-closure.md), [Phase 2B.2.2 Closure](docs/compiler/phase-2b.2.2-authority-and-invariant-closure.md), [Phase 2B.3 Drop & FFI](docs/compiler/phase-2b.3-drop-elaboration.md), [Ownership & Borrowing](docs/language-spec/ownership-and-borrowing.md), [ADR-011](docs/decisions/ADR-011-ownership-and-borrow-checking-semantics.md) |
| Structured Concurrency & Zero-GIL | `SPECIFIED` (Runtime Phase 3) | [docs/language-spec/concurrency-model.md](docs/language-spec/concurrency-model.md) |
| Self-Hosting & Bootstrap Pipeline | `SPECIFIED` | [docs/language-spec/self-hosting-and-bootstrap.md](docs/language-spec/self-hosting-and-bootstrap.md) |
| Typed Intermediate Rep (TIR — Model, Lowering & Verifier) | `IMPLEMENTED` (Phase 2C.0) | [Phase 2C.0 TIR Foundation](docs/compiler/phase-2c.0-tir-foundation.md), [ADR-009](docs/decisions/ADR-009-typed-intermediate-representation-architecture.md), [Compiler & IR Spec](docs/language-spec/compiler-and-ir-requirements.md) |
| TIR-Driven C11 Backend & Initial Native Drop Execution | `IMPLEMENTED` (Phase 2C.1; native ADT/`String` layout & drop `IMPLEMENTED` in Phase 2C.2.0–2C.2.2) | [Phase 2C.1 TIR C11 Backend](docs/compiler/phase-2c.1-tir-c11-backend.md), [Phase 2C.2 Native Layout & Resources](docs/compiler/phase-2c.2-native-layout-and-resource-representation.md), [ADR-001](docs/decisions/ADR-001-c-codegen-backend.md), [Phase 2A.2 Capability Matrix](docs/compiler/phase-2a.2-backend-capability-matrix.md) |
| C Header Binding Engine (Clang AST) | `IMPLEMENTED` (zlib) | [ADR-006](docs/decisions/ADR-006-c-header-parsing-strategy.md) |
| Phase 0B Proof of Concept | `IMPLEMENTED` | [docs/phase-0-proof-of-concept.md](docs/phase-0-proof-of-concept.md) |
| AI Structured JSON Diagnostics | `IMPLEMENTED` | [docs/ai-native-design.md](docs/ai-native-design.md) |
| AI Agent Autonomous Self-Repair | `IMPLEMENTED` | [docs/phase-0b-ai-agent-experiment.md](docs/phase-0b-ai-agent-experiment.md) |
| Empirical Benchmark Suite (30 Runs) | `IMPLEMENTED` | [benchmarks/phase0/](benchmarks/phase0/) |
| Static Linking (-static) | `BLOCKED (Environment)` | [docs/phase-0-proof-of-concept.md#4-static-linking-evaluation--environment-status](docs/phase-0-proof-of-concept.md#4-static-linking-evaluation--environment-status) |
| Production Compiler (v1.0) | `PLANNED` | [docs/roadmap.md](docs/roadmap.md) |

---

## 5. Roadmap Overview

- **Phase 0 — Proof of Concept**: Repository foundation (0A) followed by minimal parser, zlib binding slice, static native build, and AI repair demonstration (0B).
- **Phase 1 — Language Foundations**: Formal grammar, AST definitions, lexical analysis, and basic TIR.
- **Phase 2 — Core Compiler**: Type inference engine, ownership-lite verification passes, and C codegen backend.
- **Phase 3 — Toolchain & AI Integration**: Command-line interface (`won build`, `won test`), JSON diagnostics, and agent query APIs.
- **Phase 4 — Security & Validation**: Formal safety verification, sandboxing, fuzzing, and stress test suites.
- **Phase 5 — Version 1.0 Public Release**: Stabilized core language, production packaging, and public reproducible benchmarks.
- **Phase 6 — Embedded Python Integration**: Zero-cost CPython C-API embedding.
- **Phase 7 — Long-Term Ecosystem**: Native LLVM/QBE backends, standard package distribution, and language maturation.

*For detailed phase deliverables and acceptance criteria, see [docs/roadmap.md](docs/roadmap.md).*

---

## 6. Architecture & Design Documentation

Comprehensive technical documentation is maintained under [`docs/`](docs/):

- **[Project Vision](docs/vision.md)**: Mission, user personas, and target use cases.
- **[Development Roadmap](docs/roadmap.md)**: Full milestone breakdown from Phase 0 to Phase 7.
- **[Language Design](docs/language-design.md)**: Syntax, type system, pattern matching, error handling, and traits.
- **[Compiler Architecture](docs/compiler-architecture.md)**: Multi-pass pipeline, TIR representation, and codegen.
- **[Performance Principles](docs/performance-principles.md)**: Performance engineering commitments and metrics.
- **[Memory Model](docs/memory-model.md)**: Detailed mechanics of the ownership-lite memory model.
- **[C Interoperability](docs/interoperability.md)**: Header parsing, FFI semantics, and memory boundaries.
- **[AI-Native Design](docs/ai-native-design.md)**: Machine-readable queries, diagnostics, and self-repair flows.
- **[Security Model](docs/security-model.md)**: Compile-time capabilities, sandboxing, and unsafe boundaries.
- **[Benchmarking Protocol](docs/benchmarking.md)**: Empirical methodology, competitor matrix, and reproducibility rules.
- **[Phase 0B Plan](docs/phase-0-proof-of-concept.md)**: Vertical slice specification for the upcoming proof of concept.

---

## 7. Community & Governance

- **[AGENTS.md](AGENTS.md)**: Mandatory rules and operational boundaries for AI coding agents.
- **[GOVERNANCE.md](GOVERNANCE.md)**: Project management, RFC process, and maintainer responsibilities.
- **[CONTRIBUTING.md](CONTRIBUTING.md)**: Contribution guidelines and workflow.
- **[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)**: Community standards and expectations.
- **[SECURITY.md](SECURITY.md)**: Vulnerability disclosure policy.
- **[LICENSE](LICENSE)**: Apache License, Version 2.0 (`SPDX-License-Identifier: Apache-2.0`).

---

## 8. License

This repository is licensed under the **Apache License, Version 2.0** (`SPDX-License-Identifier: Apache-2.0`). See [`LICENSE`](LICENSE) for the full, unmodified legal text.

- **Trademarks (Section 6)**: This license does not grant permission to use the trade names, trademarks, service marks, or product names of **KitiLab** or **WON**, except as required for reasonable and customary use in describing the origin of the Work.
- **Third-Party Libraries & Toolchains**: External libraries and compiler/system toolchains referenced or invoked externally by WON examples or host builds (such as `zlib`, `GCC`, and `Clang`) remain subject to their own respective upstream licenses and are not relicensed under Apache-2.0.
