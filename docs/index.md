---
hide:
  - navigation
  - toc
---

<div class="won-hero">
  <div class="won-hero-split">
    <div>
      <div class="won-hero-badge">v4.7.0 (`4.7.A`) KATS NOVA · Edition 2026 · 15/15 Z+ Hardened · 100% Self-Hosted</div>
      <h1>Pythonic clarity.<br/>Native KATS speed.<br/>Hardware-sealed security.</h1>
      <p class="won-hero-sub">
        WON is a statically typed, natively compiled systems programming language with indentation-based syntax, compile-time ownership &amp; NLL borrow checking, built-in <strong>Silicon + Kernel Seal</strong> isolation, a <strong>59-module zero-<code>unsafe</code> standard library</strong>, universal editor/OS integrations, and the <strong>KATS NOVA</strong> SSA + SIMD native backend.
      </p>
      <div class="won-hero-actions">
        <a class="won-btn won-btn-primary" href="getting-started/">Get Started in 5 Minutes</a>
        <a class="won-btn won-btn-secondary" href="playground/">Interactive CLI Demos</a>
        <a class="won-btn won-btn-secondary" href="stdlib/">59-Module Stdlib</a>
        <a class="won-btn won-btn-secondary" href="security-model/">Silicon + Kernel Seal</a>
        <a class="won-btn won-btn-secondary" href="editors/">All 7 Editors &amp; OS</a>
      </div>
      <code class="won-install-pill">curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh</code>
    </div>
    <div class="won-mascot-wrap">
      <img src="assets/wontis-hero.webp" alt="Wontis — Official Mascot of the WON Programming Language" class="won-mascot-img" width="215" height="232" />
      <span class="won-mascot-caption">Wontis · Official WON Mascot</span>
    </div>
  </div>
</div>

<div class="won-kpi-grid">
  <div class="won-kpi-card">
    <div class="won-kpi-label">Compile Time</div>
    <div class="won-kpi-value">16.7 ms</div>
    <div class="won-kpi-note">#1 overall · 5.5× faster than GCC, 16× Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">SecretVault Gate</div>
    <div class="won-kpi-value">25.5 ns</div>
    <div class="won-kpi-note">Intel MPK/PKU hardware key · fail-closed</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">array_sum_2m</div>
    <div class="won-kpi-value">1.771 ms</div>
    <div class="won-kpi-note">#1 overall · 3.4× faster than C, 3.6× Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">hashmap_100k</div>
    <div class="won-kpi-value">3.724 ms</div>
    <div class="won-kpi-note">#1 overall · 16-way SwissTable SIMD</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">Core Stdlib</div>
    <div class="won-kpi-value">59 mods</div>
    <div class="won-kpi-note">Zero-unsafe API · 7 native CLI utilities</div>
  </div>
</div>

## See WON in Action

=== "Silicon + Kernel Seal"

    ```python
    import std::crypto::sha256
    import std::security::seal
    import std::strings::string

    fn main() -> i32:
        var vault = seal::vault_new(4096 as u64)
        let _ = seal::vault_write_str(&vault, 0 as u64, "signing-key-2026")
        let _ = seal::lockdown_compute_only()

        var key = seal::vault_read_string(&vault, 0 as u64, 16 as u64)
        var msg = string::string_from("authorize:tx:9981")
        var mac = sha256::hmac_sha256_string(&key, &msg)
        mac.println()

        mac.release()
        msg.release()
        key.release()
        seal::vault_destroy(&mut vault)
        return 0
    ```

    ```bash
    wonc build --seal-caps -o /tmp/signer signer.won && /tmp/signer
    ```

=== "Enums & Exhaustive Match"

    ```python
    import std::strings::string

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
        var label = string::string_from("WON 4.7.0")
        println(f"{label.as_str()} area = {res.unwrap()}")
        label.release()
        return 0
    ```

=== "JSON Query & Collections"

    ```python
    import std::json::json
    import std::strings::string

    fn main() -> i32:
        var raw = string::string_from("{\"service\":\"wonkv\",\"ports\":[8080,8443]}")
        var doc = json::parse_string(&raw)
        var path = string::string_from("ports.1")
        let node = json::query_path(&doc, &path)
        println(f"https port = {json::as_i64(&doc, node).unwrap_or(0)}")

        var pretty = json::pretty_print(&doc)
        pretty.println()

        pretty.release()
        path.release()
        raw.release()
        return 0
    ```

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
  <a class="won-card" href="playground/">
    <span class="won-card-tag">10 Scenarios</span>
    <div class="won-card-title">Interactive CLI Demos</div>
    <p>Walk through projects, KATS builds, JSON, concurrency, C interop, Silicon Seal, and AI semantic graphs right in your browser.</p>
  </a>
  <a class="won-card" href="security-model/">
    <span class="won-card-tag is-seal">Silicon + Kernel Seal</span>
    <div class="won-card-title">Security &amp; Sandboxing</div>
    <p>Hardware MPK/PKU <code>SecretVault</code>, Linux 6.10+ <code>mseal()</code>, granular seccomp + Landlock profiles, and compiler-driven <code>--seal-caps</code>.</p>
  </a>
  <a class="won-card" href="stdlib-deep-dive/">
    <span class="won-card-tag">59 Core Modules</span>
    <div class="won-card-title">Stdlib Reference &amp; Deep Dive</div>
    <p>Architecture, contracts, error semantics, and performance notes for all 59 zero-<code>unsafe</code> standard library modules.</p>
  </a>
  <a class="won-card" href="editors/">
    <span class="won-card-tag">7 Code Editors</span>
    <div class="won-card-title">Editors, .vsix &amp; Native LSP</div>
    <p>VS Code (packaged <code>.vsix</code> + <code>.won</code> icon theme), Zed, Neovim, Helix, Emacs, Sublime Text, and JetBrains — auto-installed via one script.</p>
  </a>
  <a class="won-card" href="os-integration/">
    <span class="won-card-tag">Linux &amp; macOS</span>
    <div class="won-card-title">OS File-System Integration</div>
    <p>Native <code>text/x-won</code> MIME type &amp; hicolor icons on Ubuntu/Linux and Finder UTI + QuickLook previews on macOS.</p>
  </a>
  <a class="won-card" href="ai-agent-cookbook/">
    <span class="won-card-tag">Developers &amp; Agents</span>
    <div class="won-card-title">AI Agent &amp; Dev Cookbook</div>
    <p>Syntax cheat sheet, <code>--format=json</code> compiler loops, <code>wonc graph</code>, 59-module quick lookup, native <code>won mcp</code> server, <code>won lib-verify</code>, and complete zero-<code>unsafe</code> blueprints.</p>
  </a>
</div>

## 15-Trial Fair Benchmarks (`v4.7.0 KATS NOVA`)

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


## What's New in `4.7.A`

- **Native MCP `2026-07-28`**: `server/discover`, stateless `_meta`, `structuredContent`, `-32022`, and zero-legacy OpenCode setup ([docs/mcp.md](mcp.md)).
- **Pure-Stdlib Sealed Execution (`--allow-caps=stdlib`)**: Safe compute stdlib inside `won_test_snippet` and `--seal-caps` binaries ([4.7.A Release Report](RELEASE-4.7.A-REPORT.md)).
- **Native `won_stdlib_lookup`**: Pure C11 recursive `*.won` declaration search with tokenized ranking and zero `README.md` noise.
- **Formal Verification Foundation**: 8-doc architecture spec ([Overview](architecture/formal-verification/OVERVIEW.md)) and isolated `won.proof/v1` checker prototype.
