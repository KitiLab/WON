# WON Compiler Architecture

> **Document Status**: `IMPLEMENTED` (`v4.6.0` "KATS NOVA", Edition 2026 — 100% self-hosted Go-free compiler in `compiler/wonc/`, production TIR-driven C11 backend, KATS Turbo Native `x86_64`/`aarch64` SSA IR backend with 12 GPRs, Hot/Cold layout, 8-wide SIMD, `comptime` IR VM, Proof-Carrying Optimizer, AI-Native Semantic Graph, and bit-identical Stage 2 == Stage 3 convergence)  
> **Author**: KitiLab Engineering  
> **Normative Specification**: [docs/language-spec/compiler-and-ir-requirements.md](language-spec/compiler-and-ir-requirements.md)  
> **KATS Native Backend Deep-Dive**: [docs/native-backend.md](native-backend.md)  
> **Detailed Design Records**: Typed Semantic Model · Semantic Analysis Pipeline · Backend Capability Matrix · Ownership & CFG · Borrow Checker & NLL · Drop Elaboration · TIR Foundation · TIR C11 Backend · Native Layout · ADR-010 · ADR-012

---

## 1. Architectural Overview & KATS NOVA Pipeline

The WON compiler (`wonc`, implemented 100% in WON under `compiler/wonc/`) uses a modular frontend shared across **two full self-hosted codegen backends** — a portable **C11 backend** (`--backend-c`, internal bootstrap/portability) and the **KATS Turbo Native backend** (`--backend=kats`, targeting `x86_64` SSE2 and `aarch64` NEON) — alongside an in-compiler **`comptime` IR VM** (`wonc eval`), a **Proof-Carrying Optimizer** (`--emit-proofs`), and an **AI-Native Semantic Graph** emitter (`wonc graph`).

<div class="won-arch">
  <div class="won-arch-eyebrow">WON v4.6.0 KATS NOVA — End-to-End Compilation Architecture</div>
  <div class="won-arch-flow">
    <div class="won-arch-node">
      <div class="won-arch-step">STAGE 1</div>
      <div class="won-arch-name">Lexer &amp; Parser</div>
      <div class="won-arch-desc"><code>lexer/</code>, <code>parser/</code>, <code>ast/</code>, <code>modules/</code>, <code>symbols/</code></div>
    </div>
    <div class="won-arch-node">
      <div class="won-arch-step">STAGE 2</div>
      <div class="won-arch-name">Types &amp; Monomorph</div>
      <div class="won-arch-desc"><code>types/</code>, <code>checker/</code> — traits, generics, wrapping casts</div>
    </div>
    <div class="won-arch-node">
      <div class="won-arch-step">STAGE 3</div>
      <div class="won-arch-name">Ownership &amp; NLL</div>
      <div class="won-arch-desc"><code>cfg/</code>, <code>borrow/</code>, <code>drop/</code> — affine moves &amp; DropPlan</div>
    </div>
    <div class="won-arch-node">
      <div class="won-arch-step">STAGE 4</div>
      <div class="won-arch-name">Verified TIR</div>
      <div class="won-arch-desc"><code>tir/</code>, <code>security/</code> — static capability audit</div>
    </div>
  </div>
  <div class="won-arch-divider">Downstream Codegen, Execution &amp; Introspection</div>
  <div class="won-arch-backends">
    <div class="won-arch-col is-c11">
      <div class="won-arch-col-head">
        <span class="won-arch-col-title">Production C11</span>
        <span class="won-arch-badge">--backend=c11</span>
      </div>
      <ul class="won-arch-list">
        <li><code>restrict</code>-annotated ISO C11 + wrapping casts</li>
        <li><code>clang</code> / <code>gcc -O3</code> + dead-strip</li>
        <li>Linux x64/ARM64, macOS, WASI</li>
        <li><strong>14.5 KB</strong> stripped binaries</li>
      </ul>
      <div class="won-arch-pills">
        <span class="won-arch-pill">31/31 strict C11</span>
        <span class="won-arch-pill">Seed Bootstrap</span>
      </div>
    </div>
    <div class="won-arch-col is-kats">
      <div class="won-arch-col-head">
        <span class="won-arch-col-title">KATS Turbo Native</span>
        <span class="won-arch-badge">--backend=kats</span>
      </div>
      <ul class="won-arch-list">
        <li><strong>SSA IR</strong> (<code>ir.won</code>, <code>lower.won</code>) + base SSA opt (<code>opt.won</code>)</li>
        <li><strong>Comptime VM</strong> (<code>eval.won</code>): deterministic gas-metered evaluator &amp; constant-call folding</li>
        <li><strong>Proof Engine</strong> (<code>prove.won</code>): range, non-null, div-safe &amp; escape proofs</li>
        <li><strong>Dominator + SIMD</strong> (<code>kats_dom.won</code>, <code>kats_opt.won</code>): GVN, LICM, BCE, 8-wide <code>4× v128</code></li>
        <li><strong>12-GPR RegAlloc &amp; Emit</strong> (<code>regalloc.won</code>, <code>x86_64_macos.won</code>, <code>aarch64.won</code>): Hot/Cold layout</li>
      </ul>
      <div class="won-arch-pills">
        <span class="won-arch-pill">28.5 ms build</span>
        <span class="won-arch-pill">31/31 golden</span>
        <span class="won-arch-pill">Stage 2 == Stage 3</span>
      </div>
    </div>
    <div class="won-arch-col is-graph">
      <div class="won-arch-col-head">
        <span class="won-arch-col-title">AI-Native Graph</span>
        <span class="won-arch-badge">wonc graph</span>
      </div>
      <ul class="won-arch-list">
        <li><code>compiler/wonc/graph/graph.won</code></li>
        <li>Emits <code>won.graph/v1</code> JSON with SHA-256 hash</li>
        <li>Purity classification, block/value/slot metrics, call edges, proof counts</li>
        <li><code>--diag-format=json</code> structured diagnostics</li>
      </ul>
      <div class="won-arch-pills">
        <span class="won-arch-pill">won.graph/v1</span>
        <span class="won-arch-pill">Zero-parser tooling</span>
      </div>
    </div>
  </div>
</div>

> [!NOTE]
> For formal specifications of the compiler stages, TIR, and bootstrap chain, refer directly to:
> - **[compiler-and-ir-requirements.md](language-spec/compiler-and-ir-requirements.md)**: TIR structure, basic-block CFG, and multi-backend contracts.
> - **[self-hosting-and-bootstrap.md](language-spec/self-hosting-and-bootstrap.md)**: Go-free cold bootstrap from `bootstrap/seed/wonc.won.c` and Stage 2 == Stage 3 convergence.
> - **[native-backend.md](native-backend.md)**: Full pass-by-pass documentation of `--backend=kats`, `eval.won`, `prove.won`, and `graph.won`.

---

## 2. Typed Intermediate Representation (TIR) & Fixed-Width Semantics

TIR is the central semantic boundary between the WON frontend and downstream backends:

1. **Explicit Memory Semantics**: Every move, borrow, call-move disarm, and conditional resource drop is elaborated deterministically before codegen.
2. **Control Flow Graph (CFG)**: Basic blocks with backward-CFG fixed-point NLL liveness analysis (`WON-MEM-001`..`006`) verify memory safety without a garbage collector.
3. **Target Independence & Wrapping Parity**: Both `--backend=c11` and `--backend=kats` enforce identical fixed-width two's-complement wrapping for `u8`/`i8`/`u16`/`i16`/`u32`/`i32`/`u64`/`i64` across arithmetic, shifts, and casts.

---

## 3. Codegen Backends & KATS NOVA Capabilities

| Backend / Subsystem | Flag / Command | Status | Architecture & Trade-offs |
|---|---|---|---|
| **C11** | `--backend=c11` *(default)* | **Production** | Emits `restrict`-annotated ISO C11 compiled by `clang` or `gcc` (`-O3`). Delivers universal portability (Linux x86_64/ARM64, macOS ARM64/x86_64, WASI), seamless C FFI validation, **14.5 KB** stripped binaries, and **31/31** strict C11 (`-Werror=int-conversion`) parity. |
| **KATS Turbo Native** | `--backend=kats` / `--emit-asm` | **Self-Hosted (KATS NOVA)** | Direct `.won -> SSA IR -> Comptime/Proof/Dominator/8-wide SIMD Opt -> Verify -> 12-GPR RegAlloc -> x86_64/aarch64` codegen in `compiler/wonc/codegen/kats/`. Zero LLVM/Clang/GCC/QBE codegen, **16.7 ms** builds, **0.020 ms** `fib_30`, **31/31** golden tests, and bit-identical Stage 2 == Stage 3 self-hosting ([native-backend.md](native-backend.md)). |
| **Comptime IR VM** | `wonc eval <file.won>` | **Production** | Deterministic, gas-metered SSA interpreter (`eval.won`) with purity classification and compile-time constant-call folding. |
| **Proof-Carrying Opt** | `--emit-proofs` | **Production** | Formal SSA value-range, non-null, division-safety, and stack-slot escape proofs (`prove.won`) that eliminate redundant checks and print machine-auditable proof certificates. |
| **Semantic Graph** | `wonc graph <file.won>` | **Production** | Emits `won.graph/v1` JSON (`graph.won`) containing SHA-256 content hash, purity, function/block/value/slot metrics, call edges, and proof counts. |
| **LLVM IR / QBE IL** | `--backend=llvm` / `--backend=qbe` | **Experimental** | Scalar `i64`/function/control-flow subsets for prototyping. Unsupported constructs fail fast with `WON-BE-001`. |

---

## 4. Go-Free Cold Bootstrap & Convergence

WON has zero Go dependencies and zero checked-in binary blobs. Cold bootstrap builds `wonc` from a single plain-text C11 seed (`bootstrap/seed/wonc.won.c`) using only `clang` or `gcc`:

1. **Seed → Stage 1**: Compile `bootstrap/seed/wonc.won.c` with `cc -std=c11 -O2` to produce `wonc_seed`.
2. **Stage 1 → Stage 2**: `wonc_seed` compiles `compiler/wonc/main.won` into `wonc2`.
3. **Stage 2 → Stage 3**: `wonc2` compiles `compiler/wonc/main.won` into `wonc3`.
4. **Convergence Gate**: `wonc2.won.c` and `wonc3.won.c` are verified **bit-identical** in CI (`tools/verify_all.sh`), and `--backend=kats` independently verifies **bit-identical Stage 2 == Stage 3 assembly** (`687a11ddcc0f37631c4dea85a8e41c9acdc629a1037c652b1ed1707c6900f1ce`).

---

## 5. Modular Toolchain & AI-Native Query Interface

The compiler frontend is structured cleanly for both human engineers and AI coding agents:

- **Native Zero-Python CLI (`compiler/won/main.won`)**: `won new`, `won check`, `won build`, `won run`, `won test`, `won fmt`, `won doctor`, `won publish` / `won add` / `won update`, `won bridge`, and `won lsp`.
- **AI-Native Semantic Graph & JSON Diagnostics**: `wonc graph <file.won>`, `wonc build --diag-format=json`, `won check --format=json`, `won query`, `won explain <code>`, and `won fix` expose machine-readable program graphs, proofs, diagnostics, source spans, and symbol tables with zero AI-provider lock-in (ADR-004).
