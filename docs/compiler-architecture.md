# WON Compiler Architecture

> **Document Status**: `IMPLEMENTED` (`v3.3.0`, Edition 2026 — 100% self-hosted Go-free compiler in `compiler/wonc/`, production TIR-driven C11 backend, self-hosted Native `x86_64` SSA IR backend with Passes 1–15, experimental LLVM/QBE backends, and bit-identical Stage 2 == Stage 3 convergence)  
> **Author**: KitiLab Engineering  
> **Normative Specification**: [docs/language-spec/compiler-and-ir-requirements.md](language-spec/compiler-and-ir-requirements.md)  
> **Native Backend Deep-Dive**: [docs/native-backend.md](native-backend.md)  
> **Detailed Design Records**: [Typed Semantic Model](compiler/phase-2a-typed-semantic-model.md) · [Semantic Analysis Pipeline](compiler/phase-2a-semantic-analysis.md) · [Backend Capability Matrix](compiler/phase-2a.2-backend-capability-matrix.md) · [Ownership & CFG](compiler/phase-2b.0-ownership-architecture.md) · [Borrow Checker & NLL](compiler/phase-2b.2-borrow-checker-nll-provenance.md) · [Drop Elaboration](compiler/phase-2b.3-drop-elaboration.md) · [TIR Foundation](compiler/phase-2c.0-tir-foundation.md) · [TIR C11 Backend](compiler/phase-2c.1-tir-c11-backend.md) · [Native Layout](compiler/phase-2c.2-native-layout-and-resource-representation.md) · [ADR-010](decisions/ADR-010-compiler-self-hosting-bootstrap-pipeline.md) · [ADR-012](decisions/ADR-012-native-string-aggregate-layout-and-allocator.md)

---

## 1. Architectural Overview & Dual-Backend Pipeline

The WON compiler (`wonc`, implemented 100% in WON under `compiler/wonc/`) uses a modular frontend shared across **two full self-hosted codegen backends** — a portable **C11 backend** (`--backend=c11`, default) and a direct **Native `x86_64` backend** (`--backend=native`) — plus experimental LLVM IR and QBE IL emitters.

![WON v3.3.0 Self-Hosted Compiler & Native Backend Architecture](assets/won-architecture.svg)

```text
                       WON Source Code (.won)
                                 |
                                 v
        1. Lexer & Indentation Parser (lexer/, parser/, ast/)
                                 |
                                 v
        2. Module Resolver & Symbol Table (modules/, symbols/)
                                 |
                                 v
        3. Type Checker, Traits & Monomorphization (types/, checker/)
                                 |
                                 v
        4. Ownership CFG, NLL Borrow Checker & DropPlan (cfg/, borrow/, drop/)
                                 |
                                 v
        5. Verified TIR & Static Capability Audit (tir/, security/)
                       /                   \
                      /                     \
                     v                       v
  [Production Default: --backend=c11]   [Self-Hosted Native: --backend=native]
  • restrict-annotated ISO C11          • Flat-arena Typed SSA IR (ir.won, lower.won)
  • Fixed-width wrapping casts          • 15 Optimization Passes (opt.won)
  • clang / gcc -O3 + strip             • Linear-time IR Verifier (verify.won)
  • Linux x64/ARM64, macOS, WASI        • Linear-scan RegAlloc (regalloc.won)
  • ~14.5 KB stripped binaries          • Direct Mach-O / ELF x86_64 (x86_64_macos.won)
                                        • System as/ld + cached won_rt_native.o
                                        • ~5x faster builds, zero C/LLVM codegen
```

> [!NOTE]
> For formal specifications of the compiler stages, TIR, and bootstrap chain, refer directly to:
> - **[compiler-and-ir-requirements.md](language-spec/compiler-and-ir-requirements.md)**: TIR structure, basic-block CFG, and multi-backend contracts.
> - **[self-hosting-and-bootstrap.md](language-spec/self-hosting-and-bootstrap.md)**: Go-free cold bootstrap from `bootstrap/seed/wonc.won.c` and Stage 2 == Stage 3 convergence.
> - **[native-backend.md](native-backend.md)**: Full pass-by-pass documentation of `--backend=native` (Passes 1–15).

---

## 2. Typed Intermediate Representation (TIR) & Fixed-Width Semantics

TIR is the central semantic boundary between the WON frontend and downstream backends:

1. **Explicit Memory Semantics**: Every move, borrow, call-move disarm, and conditional resource drop is elaborated deterministically before codegen.
2. **Control Flow Graph (CFG)**: Basic blocks with backward-CFG fixed-point NLL liveness analysis (`WON-MEM-001`..`006`) verify memory safety without a garbage collector.
3. **Target Independence & Wrapping Parity**: Both `--backend=c11` and `--backend=native` enforce identical fixed-width two's-complement wrapping for `u8`/`i8`/`u16`/`i16`/`u32`/`i32`/`u64`/`i64` across arithmetic, shifts, and casts.

---

## 3. Codegen Backends

| Backend | Flag | Status | Architecture & Trade-offs |
|---|---|---|---|
| **C11** | `--backend=c11` *(default)* | **Production** | Emits `restrict`-annotated ISO C11 compiled by `clang` or `gcc` (`-O3`). Delivers maximum runtime optimization, universal portability (Linux x86_64/ARM64, macOS ARM64/x86_64, WASI), seamless C FFI validation, and ~14.5 KB stripped binaries ([ADR-001](decisions/ADR-001-c-codegen-backend.md)). |
| **Native `x86_64`** | `--backend=native` / `--emit-asm` | **Self-Hosted (Passes 1–15)** | Direct `.won -> SSA IR -> Opt (1–15) -> Verify -> RegAlloc -> x86_64` codegen in `compiler/wonc/codegen/native/`. Zero LLVM/Clang/GCC/QBE codegen, **~5× faster builds**, **29/29** golden tests passing, and bit-identical Stage 2 == Stage 3 self-hosting on Linux & macOS ([native-backend.md](native-backend.md)). |
| **LLVM IR** | `--backend=llvm` / `--emit-llvm` | **Experimental** | Scalar `i64`/function/control-flow/reference subset with `noalias` on `&mut T`. Unsupported constructs fail fast with `WON-BE-001`. |
| **QBE IL** | `--backend=qbe` / `--emit-qbe` | **Experimental** | Scalar `i64`/function/control-flow subset for prototyping. Unsupported constructs fail fast with `WON-BE-001`. |

---

## 4. Go-Free Cold Bootstrap & Convergence

WON has zero Go dependencies and zero checked-in binary blobs. Cold bootstrap builds `wonc` from a single plain-text C11 seed (`bootstrap/seed/wonc.won.c`) using only `clang` or `gcc`:

1. **Seed → Stage 1**: Compile `bootstrap/seed/wonc.won.c` with `cc -std=c11 -O2` to produce `wonc_seed`.
2. **Stage 1 → Stage 2**: `wonc_seed` compiles `compiler/wonc/main.won` into `wonc2`.
3. **Stage 2 → Stage 3**: `wonc2` compiles `compiler/wonc/main.won` into `wonc3`.
4. **Convergence Gate**: `wonc2.won.c` and `wonc3.won.c` are verified **bit-identical** in CI (`tools/verify_all.sh`), and `--backend=native` independently verifies **bit-identical Stage 2 == Stage 3 `x86_64` assembly** on both Linux and macOS.

---

## 5. Modular Toolchain & AI-Native Query Interface

The compiler frontend is structured cleanly for both human engineers and AI coding agents:

- **Native Zero-Python CLI (`compiler/won/main.won`)**: `won new`, `won check`, `won build`, `won run`, `won test`, `won fmt`, `won doctor`, `won publish` / `won add` / `won update`, `won bridge`, and `won lsp`.
- **Vendor-Agnostic JSON Diagnostics**: `won check --format=json`, `won query`, `won explain <code>`, and `won fix` expose structured diagnostics, source spans, and symbol tables with zero AI-provider lock-in ([ADR-004](decisions/ADR-004-ai-independent-compiler-query-interface.md)).
