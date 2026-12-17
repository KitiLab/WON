# WON 4.2.0 ("AETHER Turbo") Documentation

<p class="won-meta-line">
  Edition 2026 · 100% Self-Hosted (C11 + KATS Native x86_64/ARM64) · Comptime VM + Proof Engine + Semantic Graph · Apache-2.0 / MIT · <a href="https://github.com/KitiLab/WON">GitHub</a>
</p>

WON is a statically typed, natively compiled systems programming language with indentation-based syntax, compile-time ownership and NLL borrow checking, zero garbage collection, and zero GIL. **WON v4.2.0 ("AETHER Turbo")** upgrades the 100% self-hosted compiler (`wonc`) with four integrated capabilities on top of its shared Typed SSA IR: **KATS Turbo** (12 GPRs, Hot/Cold block layout, 4-wide `2× v128` SIMD), a deterministic **`comptime` IR VM** (`wonc eval`), a **Proof-Carrying Optimizer** (`--emit-proofs`), and an **AI-Native Semantic Graph** (`wonc graph`). **v4.2.0** builds on the 4-wave **63/63** security & soundness audit with Wave A DX fixes: non-consuming `&self`/`&mut self` method-receiver borrows, Ubuntu `umask 0002` `0600` cache fix + `--release` shipped `wonc`, pre-inline `wonc graph` purity & call edges, `--target=<triple>`, `--backend`/`--template` validation, and full `line:col` human diagnostics. **v4.2.0 (Wave B)** closes the C11/KATS parity bugs found in independent sandbox evaluation: full statement and nested-`match` emission in C11 `match` arms, non-generic `impl` `Type::method()` dispatch and `&mut` receiver calls in C11, KATS `WON-NAT-003` fix on all-early-return aggregate matches, unoptimized `call_edges` in `wonc graph`, explicit `WON-PAT-001` diagnostics for nested pattern bindings, and `--help` handling on `wonc` subcommands. **v4.2.0 (KATS Hyperion)** pushes the KATS native backend past GCC `-O3` (C11) on all four core benchmarks via 8-wide (`4× v128`, 64-byte cache-line) strength-reduced SIMD vectorization, dominator-exact loop alignment, zero-overhead empty-trampoline forwarding, proven non-zero `bsfq` elision, direct Linux `/usr/bin/ld` linking, and a content-addressed SHA-256 `.o` object cache.

## Documentation Index

<div class="won-doc-index" markdown="1">
  <div class="won-doc-index-item" markdown="1">
  [Getting Started](getting-started.md)
  Install WON, compile your first program with C11 or `--backend=kats`, run `wonc eval`, and inspect proofs and graphs.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Language Specification](language-spec/README.md)
  Formal syntax, types, affine ownership and NLL borrowing, `match`, generics, traits, and `unsafe` FFI.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Standard Library (`std/`)](stdlib.md)
  `Vec`, aligned 64-bit `HashMap`, `Arena`, `Mutex`/`Scope`, `SpscI64`, SIMD `tensor`, portable GPU, and `Poller`.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Embedded Python & Interop](embedded-python.md)
  In-process CPython embedding via `PyMemoryView`, plus Apache Arrow and DLPack C-ABI adapters.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [CLI & Toolchain](toolchain/CLI-AND-TOOLCHAIN.md)
  Native `won` CLI, `wonc eval`, `wonc graph`, `--emit-proofs`, `--diag-format=json`, `won check`, `won query`, `won fix`, and `won fmt`.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Package Registry & LSP](registry.md)
  Sparse registry (`won publish`, `won add`, `won update`), semantic `won lsp`, and the VS Code extension.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Compiler & Bootstrap](compiler-architecture.md)
  AETHER Core pipeline, Typed IR (TIR), dual C11 + KATS Native (`x86_64` / `aarch64`) codegen, and bit-identical Stage 2 == Stage 3 convergence.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [KATS Native Backend](native-backend.md)
  12-GPR linear-scan regalloc, Hot/Cold block layout, 4-wide SIMD, `eval.won` comptime VM, `prove.won` proof engine, and `graph.won`.
  </div>
  <div class="won-doc-index-item" markdown="1">
  [Benchmarks (v4.0)](benchmarks-latest.md)
  15-trial fair benchmarks for WON C11 and WON KATS vs. C11, C++17, Rust, and Python 3, plus the multi-core HPC suite.
  </div>
</div>

## Quick Install

WON requires only a C11 compiler (`clang` or `gcc`):

```bash
curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
won version && won doctor
```

For source bootstrap and a complete walkthrough, see the [Getting Started Tutorial](getting-started.md).

## Compiler Backends

| Backend | Flag | Status | Supported Scope |
|---|---|---|---|
| **C11** | `--backend=c11` *(default)* | **Production** | Full Edition 2026 language, `std/`, C FFI, NLL + `Drop`, Linux x86_64/ARM64, macOS ARM64/x86_64, WASI (`--target=wasm32-wasi`), **14.5 KB** stripped binaries. |
| **KATS Native (`x86_64` / `aarch64`)** | `--backend=kats` / `--emit-asm` | **Self-Hosted (AETHER Core)** | 12-GPR regalloc, Hot/Cold block layout, 4-wide `2× v128` SSE2/NEON SIMD, `comptime` IR VM (`wonc eval`), proof-carrying optimizer (`--emit-proofs`), and semantic graph (`wonc graph`) ([details](native-backend.md)). **31/31** golden tests, **28.5 ms** builds, and bit-identical Stage 2 == Stage 3 self-hosting. |

## AETHER Core Architecture

<div class="won-arch">
  <div class="won-arch-eyebrow">WON v4.2.0 — 100% Self-Hosted Compiler Pipeline</div>
  <div class="won-arch-flow">
    <div class="won-arch-node">
      <div class="won-arch-step">01 · FRONTEND</div>
      <div class="won-arch-name">Lexer &amp; Parser</div>
      <div class="won-arch-desc">Indentation AST, module resolver, symbol tables.</div>
    </div>
    <div class="won-arch-node">
      <div class="won-arch-step">02 · SEMANTICS</div>
      <div class="won-arch-name">Types &amp; Monomorph</div>
      <div class="won-arch-desc">Traits, generics, fixed-width integer checking.</div>
    </div>
    <div class="won-arch-node">
      <div class="won-arch-step">03 · SAFETY</div>
      <div class="won-arch-name">NLL Borrow &amp; Drop</div>
      <div class="won-arch-desc">Affine moves, backward-CFG liveness, DropPlan.</div>
    </div>
    <div class="won-arch-node">
      <div class="won-arch-step">04 · VERIFIED IR</div>
      <div class="won-arch-name">TIR &amp; Capability Audit</div>
      <div class="won-arch-desc">Static security audit + shared typed IR boundary.</div>
    </div>
  </div>
  <div class="won-arch-divider">Shared Verified TIR / Flat-Arena Typed SSA IR</div>
  <div class="won-arch-backends">
    <div class="won-arch-col is-c11">
      <div class="won-arch-col-head">
        <span class="won-arch-col-title">C11 Backend</span>
        <span class="won-arch-badge">--backend=c11</span>
      </div>
      <ul class="won-arch-list">
        <li><strong>ISO C11</strong> with <code>restrict</code> &amp; wrapping casts</li>
        <li>Compiled via <code>clang</code> / <code>gcc -O3</code></li>
        <li>Linux x64/ARM64, macOS, WASI</li>
        <li>Cold seed bootstrap (<code>Stage 1 == Stage 2</code>)</li>
      </ul>
      <div class="won-arch-pills">
        <span class="won-arch-pill">14.5 KB binary</span>
        <span class="won-arch-pill">31/31 strict C11</span>
      </div>
    </div>
    <div class="won-arch-col is-kats">
      <div class="won-arch-col-head">
        <span class="won-arch-col-title">KATS Turbo Native</span>
        <span class="won-arch-badge">--backend=kats</span>
      </div>
      <ul class="won-arch-list">
        <li><strong><code>eval.won</code></strong>: Deterministic gas-metered <code>comptime</code> VM + purity folding</li>
        <li><strong><code>prove.won</code></strong>: Value-range, non-null, div-safe &amp; escape proofs (<code>--emit-proofs</code>)</li>
        <li><strong><code>kats_opt.won</code></strong>: Dominator GVN, LICM, BCE, 4-wide <code>2× v128</code> SIMD</li>
        <li><strong><code>regalloc.won</code></strong>: <strong>Loop-Weighted 12 GPRs</strong> + 16-Way SwissTable SIMD → x86_64 SSE2 &amp; ARM64 NEON</li>
      </ul>
      <div class="won-arch-pills">
        <span class="won-arch-pill">28.5 ms build</span>
        <span class="won-arch-pill">0.619 ms fib_30</span>
        <span class="won-arch-pill">Stage 2 == Stage 3</span>
      </div>
    </div>
    <div class="won-arch-col is-graph">
      <div class="won-arch-col-head">
        <span class="won-arch-col-title">Semantic Graph</span>
        <span class="won-arch-badge">wonc graph</span>
      </div>
      <ul class="won-arch-list">
        <li><strong><code>graph.won</code></strong> emits <code>won.graph/v1</code> JSON</li>
        <li>SHA-256 content hash &amp; purity flags</li>
        <li>Call edges, block/value/slot counts</li>
        <li>Proof telemetry &amp; <code>--diag-format=json</code></li>
      </ul>
      <div class="won-arch-pills">
        <span class="won-arch-pill">won.graph/v1</span>
        <span class="won-arch-pill">AI-native JSON</span>
      </div>
    </div>
  </div>
</div>

## Fair Benchmarks (v4.2.0)

<div class="won-chart-grid">
  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title"><code>fib_30</code> — Recursive Compute (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">0.619</span><div class="won-vbar-fill is-kats" style="height:29.4%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.117</span><div class="won-vbar-fill" style="height:54.5%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.164</span><div class="won-vbar-fill" style="height:55.5%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.204</span><div class="won-vbar-fill is-c11" style="height:57.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">2.103</span><div class="won-vbar-fill is-rust" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl">C11</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl">Rust</span>
    </div>
    <div class="won-chart-foot">Python 3: <strong>71.245 ms</strong> · WON KATS is <strong>1.9× faster than C</strong> and <strong>3.4× faster than Rust</strong>.</div>
  </div>

  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title">Cold Compile Time (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">28.5</span><div class="won-vbar-fill is-kats" style="height:5.9%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">89.5</span><div class="won-vbar-fill" style="height:18.5%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">196.6</span><div class="won-vbar-fill is-c11" style="height:40.4%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">249.1</span><div class="won-vbar-fill is-rust" style="height:51.9%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">486.1</span><div class="won-vbar-fill" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C11<br>(GCC)</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl">Rust</span>
      <span class="won-vbar-lbl">C++17</span>
    </div>
    <div class="won-chart-foot">WON KATS builds <strong>3.1× faster than GCC</strong> and <strong>8.7× faster than Rust</strong>.</div>
  </div>
</div>

Full 15-trial charts (`array_sum_2m`, `fnv1a_5m`, `hashmap_100k`), tables, checksums, and reproduction commands are on the [Benchmarks (v4.0)](benchmarks-latest.md) page.
