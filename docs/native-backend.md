# KATS Native Backend (`--backend=kats`)

**KATS** (**K**ernel **A**OT **T**race & **S**IMD) is WON's self-hosted native optimizing compiler backend inside `compiler/wonc/codegen/kats/`.

It does **not** use LLVM, Clang, GCC, or QBE to generate code. It emits native **`x86_64`** (SSE2) and **`aarch64`** (NEON) assembly directly for **macOS (Mach-O)** and **Linux (ELF)**, links against a tiny cached runtime object (`std/runtime/won_rt_native.c`), passes **29/29 golden test suites** with exact `--backend=c11` parity, and achieves **bit-identical Stage 2 == Stage 3 self-hosting**.

## Pipeline Overview

```text
Checked AST + TypeContext + MonoTable + DropPlan
                    |
                    v
    Typed SSA IR with Block Parameters (ir.won, lower.won)
                    |
                    v
    Base SSA Opt + Inlining + TRE (opt.won)
                    |
                    v
    KATS Dominator-SSA & SIMD Passes (kats_dom.won, kats_opt.won)
                    |
                    v
    Strict IR Verifier (verify.won)
                    |
                    v
    Linear-Scan Register Allocator (regalloc.won)
                    |
                    v
    x86_64 (SSE2) / aarch64 (NEON) Emitter (x86_64_macos.won, aarch64.won)
                    |
                    v
    System Assembler & Linker + cached won_rt_native.o -> Native Binary
```

## Source Modules (`compiler/wonc/codegen/kats/`)

| File | Role |
|---|---|
| `ir.won` | Flat-arena typed SSA IR with block parameters and portable `v128` SIMD opcodes (`op_v128_zero`, `op_v128_load`, `op_v128_paddq`, `op_v128_hadd_i64x2`). |
| `lower.won` | Lowers checked AST + `MonoTable` + `DropPlan` to SSA IR, including direct `won_rt_*` intrinsics, SplitMix64 inline hashing, fixed-width wrapping `op_trunc`, and conditional drop flags. |
| `opt.won` | Scalar slot canonicalization, register-pressure-aware Pruned SSA `mem2reg`, constant folding & DCE, algebraic strength reduction, aggregate SROA, widened multi-block inlining with cold-allocator outlining, and associative-`+` self-tail-recursion elimination. |
| `kats_dom.won` | Reverse post-order (RPO) CFG ordering, Cooper-Harvey-Kennedy Dominator Tree (`idom`, `dominates`), and natural loop + preheader detection. |
| `kats_opt.won` | Pre-TRE recurrence specialization, dominator-tree GVN + local load forwarding, LICM + dead/empty-loop elimination, dominated bounds-check elimination + single-predecessor constant-phi branch folding, and post-pass DCE. |
| `verify.won` | Linear-time IR verifier enforcing block completeness, edge-argument arity/types, strict type soundness, and stack-slot bounds before code emission. |
| `regalloc.won` | Linear-scan register allocator with backward-edge liveness, zero-frame leaf parameter allocation, and loop back-edge induction coalescing. |
| `x86_64_macos.won` | System V AMD64 instruction selector and SSE2 emitter for macOS Mach-O and Linux ELF. |
| `aarch64.won` | AAPCS64 / Darwin ARM64 instruction selector and NEON emitter for macOS Apple Silicon (`--target macos-arm64`) and Linux `aarch64` (`--target linux-arm64-gnu`). |

## Usage

```bash
# Build and run a native binary with KATS
wonc build --backend=kats hello.won -o /tmp/hello
/tmp/hello

# Emit native assembly for inspection
wonc build --backend=kats --emit-asm hello.won -o /tmp/hello

# Cross-emit macOS Apple Silicon ARM64 Mach-O assembly
wonc build --backend=kats --target macos-arm64 --emit-asm compiler/wonc/main.won -o /tmp/wonc_arm64
```

## Reproducible Self-Hosting (Stage 2 == Stage 3)

```bash
wonc build --backend=kats compiler/wonc/main.won -o /tmp/wonc_kats_s1
/tmp/wonc_kats_s1 build --backend=kats compiler/wonc/main.won -o /tmp/wonc_kats_s2
/tmp/wonc_kats_s1 build --backend=kats --emit-asm compiler/wonc/main.won -o /tmp/stage2
/tmp/wonc_kats_s2 build --backend=kats --emit-asm compiler/wonc/main.won -o /tmp/stage3
shasum -a 256 /tmp/stage2.s /tmp/stage3.s
```

Verified bit-identical on `Linux x86_64`:
- **KATS (`Stage 2 == Stage 3`)**: `9cf0d7c4e4ac797f2869cf168949dbc09d1117a995858151f7437ee4904cde49`
- **C11 Bootstrap Seed (`Stage 1 == Stage 2`)**: `cdb17b888060c793775871f71ffa01c5163c341875cf3f6d10ef43227c0dfda3`

For full 15-trial multi-language measurements, see [Benchmarks (v3.3)](benchmarks-latest.md).
