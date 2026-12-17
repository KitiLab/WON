# KATS Native Backend & AETHER Turbo (`--backend=kats`)

**KATS** (**K**ernel **A**OT **T**race & **S**IMD) is WON's self-hosted native optimizing compiler backend inside `compiler/wonc/codegen/kats/`. In **WON v4.2.0 ("AETHER Turbo")**, KATS expands into a four-pillar native engine: **KATS Turbo** (12 GPRs, Hot/Cold block layout, 8-wide `4× v128` SIMD), a deterministic **`comptime` IR VM** (`eval.won`), a **Proof-Carrying Optimizer** (`prove.won`), and an **AI-Native Semantic Graph** (`compiler/wonc/graph/graph.won`).

It does **not** use LLVM, Clang, GCC, or QBE to generate code. It emits native **`x86_64`** (SSE2) and **`aarch64`** (NEON) assembly directly for **macOS (Mach-O)** and **Linux (ELF)**, links against a tiny cached runtime object (`std/runtime/won_rt_native.c`), passes **31/31 golden test suites** with exact `--backend=c11` parity, and achieves **bit-identical Stage 2 == Stage 3 self-hosting**.

## Pipeline Overview

<div class="won-arch">
  <div class="won-arch-eyebrow">KATS v4.2.0 AETHER Turbo — SSA Pipeline</div>
  <div class="won-arch-flow">
    <div class="won-arch-node">
      <div class="won-arch-step">1 · LOWER</div>
      <div class="won-arch-name">Typed SSA IR</div>
      <div class="won-arch-desc"><code>ir.won</code> &amp; <code>lower.won</code> — flat-arena block-param SSA + <code>v128</code> ops.</div>
    </div>
    <div class="won-arch-node">
      <div class="won-arch-step">2 · EVAL &amp; PROVE</div>
      <div class="won-arch-name">Comptime &amp; Proofs</div>
      <div class="won-arch-desc"><code>eval.won</code> purity folding + <code>prove.won</code> range/null/div/escape proofs.</div>
    </div>
    <div class="won-arch-node">
      <div class="won-arch-step">3 · OPTIMIZE</div>
      <div class="won-arch-name">Dominator &amp; 4-Wide SIMD</div>
      <div class="won-arch-desc"><code>opt.won</code>, <code>kats_dom.won</code>, <code>kats_opt.won</code> — GVN, LICM, BCE, <code>4× v128</code>.</div>
    </div>
    <div class="won-arch-node">
      <div class="won-arch-step">4 · EMIT</div>
      <div class="won-arch-name">12-GPR &amp; Hot/Cold Asm</div>
      <div class="won-arch-desc"><code>verify.won</code> → <code>regalloc.won</code> (12 GPRs) → <code>x86_64</code> / <code>aarch64</code>.</div>
    </div>
  </div>
</div>

## Source Modules (`compiler/wonc/codegen/kats/` & `graph/`)

| File | Role |
|---|---|
| `ir.won` | Flat-arena typed SSA IR with block parameters and portable `v128` SIMD opcodes (`op_v128_zero`, `op_v128_load`, `op_v128_paddq`, `op_v128_hadd_i64x2`, `op_v128_match_byte`, `op_ctz64`). |
| `lower.won` | Lowers checked AST + `MonoTable` + `DropPlan` to SSA IR, including direct `won_rt_*` intrinsics, SplitMix64 inline hashing, fixed-width wrapping `op_trunc`, and conditional drop flags. |
| `opt.won` | Scalar slot canonicalization, register-pressure-aware Pruned SSA `mem2reg`, constant folding & DCE, algebraic strength reduction, aggregate SROA, widened multi-block inlining with cold-allocator outlining, and associative-`+` self-tail-recursion elimination. |
| `eval.won` | **M2 (`comptime` IR VM)**: Deterministic, gas-metered SSA interpreter (`wonc eval`), function purity classifier, and compile-time constant-call folding. |
| `prove.won` | **M3 (Proof-Carrying Optimizer)**: SSA value-range, non-null, division-safety, and stack-slot escape analysis powering `--emit-proofs` and redundant-check elimination. |
| `kats_dom.won` | Reverse post-order (RPO) CFG ordering, Cooper-Harvey-Kennedy Dominator Tree (`idom`, `dominates`), and natural loop + preheader detection. |
| `kats_opt.won` | Pre-TRE recurrence specialization, dominator-tree GVN + local load forwarding, readonly slot load hoisting, LICM + dead/empty-loop elimination, dominated & proof-driven BCE, 64-bit `op_trunc` unwrapping for **8-wide (`4× v128`) SIMD auto-vectorization**, and post-pass DCE. |
| `verify.won` | Linear-time IR verifier enforcing block completeness, edge-argument arity/types, strict type soundness, and stack-slot bounds before code emission. |
| `regalloc.won` | **Loop-Weighted 12-GPR** linear-scan register allocator using `dom_info.in_loop` nesting weights (`1`/`10`/`100`/`1000`) to pin hot loop variables in registers, with backward-edge liveness, zero-frame leaf parameter allocation, and loop back-edge coalescing. |
| `x86_64_macos.won` | System V AMD64 instruction selector and SSE2 (`paddq`, `pcmpeqb`+`pmovmskb` 16-way SwissTable probing, `bsfq`) emitter with **Hot/Cold layout**, unconditional immediate folding, `testq` zero-compare peephole, and dead-block pruning for macOS Mach-O and Linux ELF. |
| `aarch64.won` | AAPCS64 / Darwin ARM64 instruction selector and NEON (`add v*.2d`, `cmeq`+`addp` 16-way SwissTable bitmask, `rbit`+`clz`) emitter for macOS Apple Silicon (`--target macos-arm64`) and Linux `aarch64` (`--target linux-arm64-gnu`). |
| `../graph/graph.won` | **M4 (AI-Native Semantic Graph)**: Emits `won.graph/v1` JSON (`wonc graph`) with SHA-256 content hash, purity, block/value/slot metrics, call edges, and proof counts. |

## Usage

```bash
# Build and run a native binary with KATS Turbo
wonc build --backend=kats hello.won -o /tmp/hello && /tmp/hello

# Evaluate pure SSA IR directly in the deterministic comptime VM
wonc eval tests/golden/v4_0_comptime_eval/test_v4_0_comptime_eval.won

# Build with proof-carrying optimization telemetry
wonc build --backend=kats --emit-proofs tests/golden/v4_0_proofs/test_v4_0_proofs.won -o /tmp/proofs

# Export the AI-native won.graph/v1 semantic graph JSON
wonc graph tests/golden/v4_0_proofs/test_v4_0_proofs.won | python3 -m json.tool

# Cross-emit macOS Apple Silicon ARM64 Mach-O assembly
wonc build --backend=kats --target macos-arm64 --emit-asm compiler/wonc/main.won -o /tmp/wonc_arm64
```

## Live AETHER Turbo Proof & VM Output

- **`wonc eval tests/golden/v4_0_comptime_eval/test_v4_0_comptime_eval.won`**: `0 (steps: 112)` (~2 ms).
- **`--emit-proofs` on `test_v4_0_proofs.won`**: `funcs=3 checks_eliminated=6 range=6 non_null=0 div_safe=1 non_escaping_slots=14`.
- **`--emit-proofs` on self-hosted `compiler/wonc/main.won`**: `funcs=1161 div_safe=105 non_escaping_slots=21246`.

## Reproducible Self-Hosting (Stage 2 == Stage 3)

```bash
wonc build --backend=kats compiler/wonc/main.won -o /tmp/wonc_kats_s1
/tmp/wonc_kats_s1 build --backend=kats compiler/wonc/main.won -o /tmp/wonc_kats_s2
/tmp/wonc_kats_s1 build --backend=kats --emit-asm compiler/wonc/main.won -o /tmp/stage2
/tmp/wonc_kats_s2 build --backend=kats --emit-asm compiler/wonc/main.won -o /tmp/stage3
shasum -a 256 /tmp/stage2.s /tmp/stage3.s
```

Verified bit-identical on `Linux x86_64` (`v4.2.0`):
- **KATS (`Stage 2 == Stage 3`)**: `687a11ddcc0f37631c4dea85a8e41c9acdc629a1037c652b1ed1707c6900f1ce`
- **C11 Bootstrap Seed (`Stage 1 == Stage 2`)**: `ca1d5a5d47c591dcfb0793a5ffb39570e8e1855e84758bf8ab7f2d9df07b8f1e`

For full 15-trial multi-language measurements, see [Benchmarks (v4.2)](benchmarks-latest.md).
