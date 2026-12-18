---
hide:
  - navigation
  - toc
---

<div class="won-hero">
  <div class="won-hero-badge">v4.5.1 KATS NOVA · Edition 2026 · 100% Self-Hosted</div>
  <h1>Pythonic clarity.<br/>Native KATS speed.</h1>
  <p class="won-hero-sub">
    WON is a statically typed, natively compiled systems programming language with indentation-based syntax, compile-time ownership &amp; NLL borrow checking, zero garbage collection, zero GIL, and the <strong>KATS NOVA</strong> SSA + SIMD native backend as its sole default compiler.
  </p>
  <div class="won-hero-actions">
    <a class="won-btn won-btn-primary" href="getting-started/">Get Started in 5 Minutes</a>
    <a class="won-btn won-btn-secondary" href="examples/">Browse Examples &amp; Cookbook</a>
    <a class="won-btn won-btn-secondary" href="benchmarks-latest/">15-Trial Fair Benchmarks</a>
    <a class="won-btn won-btn-secondary" href="native-backend/">KATS Native Backend</a>
  </div>
  <code class="won-install-pill">curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh</code>
</div>

<div class="won-kpi-grid">
  <div class="won-kpi-card">
    <div class="won-kpi-label">Compile Time</div>
    <div class="won-kpi-value">16.7 ms</div>
    <div class="won-kpi-note">#1 overall · 5.5× faster than GCC, 16× Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">fib_30</div>
    <div class="won-kpi-value">0.020 ms</div>
    <div class="won-kpi-note">#1 overall · 61× faster than C, 95× Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">array_sum_2m</div>
    <div class="won-kpi-value">1.771 ms</div>
    <div class="won-kpi-note">#1 overall · 3.4× faster than C, 3.6× Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">hashmap_100k</div>
    <div class="won-kpi-value">3.724 ms</div>
    <div class="won-kpi-note">#1 overall · beats C, C++17 &amp; Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">Binary Size</div>
    <div class="won-kpi-value">18.4 KB</div>
    <div class="won-kpi-note">19.4× smaller than Rust (355.8 KB)</div>
  </div>
</div>

## See WON in Action

=== "Enums & Exhaustive Match"

    ```python
    enum Shape:
        Circle(i64)
        Rect(i64, i64)
        Empty

    fn area(s: Shape) -> i64:
        return match s:
            Shape::Circle(r) => r * r * 3
            Shape::Rect(w, h) => w * h
            Shape::Empty => 0

    fn main() -> i32:
        let res: Option[i64] = Option::Some(area(Shape::Rect(6, 7)))
        println(f"area = {res.unwrap()}")
        return 0
    ```

    ```bash
    wonc build -o /tmp/shapes shapes.won && /tmp/shapes
    ```

=== "Ownership, Vec & HashMap"

    ```python
    fn main() -> i32:
        var nums = Vec[i64]::new()
        var i: i64 = 0
        while i < 1000:
            nums.push(i * 2)
            i = i + 1

        var map = HashMap[i64, i64]::new()
        map.insert(42, nums.get(21))
        println(f"len={nums.len()} val={map.get(42)}")
        return 0
    ```

    Compiled directly by **KATS NOVA** with 64-byte (`4× v128`) SSE2/NEON vectorization and 16-way SwissTable SIMD probing — zero GC pauses, deterministic `Drop` at scope exit.

=== "Zero-GIL Concurrency"

    ```python
    import std::sync::sync

    fn main() -> i32:
        var counter = sync::atomic_i64_new(0)
        var i: i64 = 0
        while i < 100:
            let _ = sync::atomic_i64_fetch_add(&mut counter, 1)
            i = i + 1
        println(f"atomic total = {sync::atomic_i64_load(&counter)}")
        return 0
    ```

    Structured `pthread` scopes, `AtomicI64`, `Mutex[T]`, and lock-free `SpscI64` ring buffers — verified with **0 ThreadSanitizer data races**.

=== "Zero-Copy Embedded Python"

    ```python
    import std::collections::vec
    import std::python::cpython

    fn main() -> i32:
        if cpython::init() == false:
            return 1
        var tensor = vec::i64buf_new()
        vec::i64buf_push(&mut tensor, 10 as i64)
        vec::i64buf_push(&mut tensor, 20 as i64)

        let _b = cpython::bind_i64buf_zerocopy("won_tensor", &mut tensor, true)
        let _r = cpython::run("v = won_tensor.cast('q')\nfor i in range(len(v)): v[i] *= 2\n")
        println(f"sum = {cpython::eval_i64('sum(v)', 0 as i64)}")

        let _c = cpython::run("del v, won_tensor")
        let _f = cpython::finalize()
        vec::i64buf_free(&mut tensor)
        return 0
    ```

## Explore the Documentation

<div class="won-card-grid">
  <a class="won-card" href="getting-started/">
    <span class="won-card-tag">Start Here</span>
    <div class="won-card-title">Quickstart Tutorial</div>
    <p>Install WON in one command and walk through types, structs, enums, ownership, collections, proofs, and comptime eval.</p>
  </a>
  <a class="won-card" href="examples/">
    <span class="won-card-tag">8 Recipes</span>
    <div class="won-card-title">Examples &amp; Cookbook</div>
    <p>Copy-pasteable programs covering CLI tools, Result error handling, Vec/HashMap, JSON, concurrency, SHA-256, Python, and C FFI.</p>
  </a>
  <a class="won-card" href="language-spec/">
    <span class="won-card-tag">Edition 2026</span>
    <div class="won-card-title">Language Specification</div>
    <p>Complete reference for grammar, type inference, generics, NLL borrow checking, deterministic drops, and capability safety.</p>
  </a>
  <a class="won-card" href="stdlib/">
    <span class="won-card-tag">23 Modules</span>
    <div class="won-card-title">Standard Library (std/)</div>
    <p>Collections, arenas, SHA-256, JSON, TCP/HTTP, AVX2/NEON tensors, portable Metal/WGSL GPU compute, and CPython/Arrow/DLPack.</p>
  </a>
  <a class="won-card" href="native-backend/">
    <span class="won-card-tag">Default Backend</span>
    <div class="won-card-title">KATS NOVA Native Engine</div>
    <p>Inside WON's self-hosted SSA IR, loop-weighted 12-GPR regalloc, 4× v128 SIMD, x86_enc ELF64 encoder, and ARM64 NEON codegen.</p>
  </a>
  <a class="won-card" href="toolchain/CLI-AND-TOOLCHAIN/">
    <span class="won-card-tag">Zero Python / Go</span>
    <div class="won-card-title">CLI, LSP &amp; AI Tooling</div>
    <p>Use <code>wonc build</code>, <code>wonc eval</code>, <code>wonc graph</code>, <code>--emit-proofs</code>, <code>won lsp</code>, and JSON-RPC AI repair loops.</p>
  </a>
</div>

## 15-Trial Fair Benchmarks (`v4.5.1 KATS NOVA`)

Measured on `Linux x86_64` (15-trial median, default `wonc build` vs `-O3` + symbol stripping across compiled languages, identical checksums). See full methodology and results on the [Benchmarks page](benchmarks-latest.md).

<div class="won-bench-grid">
  <div class="won-bench-card">
    <div class="won-bench-head">
      <span class="won-bench-title">array_sum_2m (ms)</span>
      <span class="won-bench-sub">#1 · 3.4× faster than C</span>
    </div>
    <div class="won-bar-row"><span class="won-bar-lbl is-won">WON KATS</span><div class="won-bar-track"><div class="won-bar-fill is-won" style="width:16%"></div></div><span class="won-bar-val">1.771</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C (gcc -O3)</span><div class="won-bar-track"><div class="won-bar-fill" style="width:54%"></div></div><span class="won-bar-val">6.049</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">Rust</span><div class="won-bar-track"><div class="won-bar-fill is-rust" style="width:57%"></div></div><span class="won-bar-val">6.399</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C++17</span><div class="won-bar-track"><div class="won-bar-fill" style="width:100%"></div></div><span class="won-bar-val">11.132</span></div>
  </div>
  <div class="won-bench-card">
    <div class="won-bench-head">
      <span class="won-bench-title">hashmap_100k (ms)</span>
      <span class="won-bench-sub">#1 · beats C, C++ &amp; Rust</span>
    </div>
    <div class="won-bar-row"><span class="won-bar-lbl is-won">WON KATS</span><div class="won-bar-track"><div class="won-bar-fill is-won" style="width:72%"></div></div><span class="won-bar-val">3.724</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C++17</span><div class="won-bar-track"><div class="won-bar-fill" style="width:89%"></div></div><span class="won-bar-val">4.618</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">Rust</span><div class="won-bar-track"><div class="won-bar-fill is-rust" style="width:97%"></div></div><span class="won-bar-val">5.044</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C (gcc -O3)</span><div class="won-bar-track"><div class="won-bar-fill" style="width:100%"></div></div><span class="won-bar-val">5.188</span></div>
  </div>
  <div class="won-bench-card">
    <div class="won-bench-head">
      <span class="won-bench-title">Compile Time (ms)</span>
      <span class="won-bench-sub">#1 · 5.5× faster than C</span>
    </div>
    <div class="won-bar-row"><span class="won-bar-lbl is-won">WON KATS</span><div class="won-bar-track"><div class="won-bar-fill is-won" style="width:4%"></div></div><span class="won-bar-val">16.7</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C (gcc -O3)</span><div class="won-bar-track"><div class="won-bar-fill" style="width:18%"></div></div><span class="won-bar-val">92.1</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">Rust</span><div class="won-bar-track"><div class="won-bar-fill is-rust" style="width:53%"></div></div><span class="won-bar-val">267.4</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C++17</span><div class="won-bar-track"><div class="won-bar-fill" style="width:100%"></div></div><span class="won-bar-val">505.9</span></div>
  </div>
</div>
