# WON v4.0.0 (AETHER Core) Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-16T19:19:50Z`  
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust). **WON (KATS)** uses the zero-C-codegen `--backend=kats` Dominator-SSA, 12-GPR, Hot/Cold layout, Proof-Carrying, and 4-wide (`2× v128`) SIMD native optimizer directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

<div class="won-kpi-strip">
  <div class="won-kpi-card is-highlight">
    <div class="won-kpi-value">0.636 ms</div>
    <div class="won-kpi-label">fib_30 (WON KATS)</div>
    <div class="won-kpi-sub">1.8× faster than C · 3.3× faster than Rust</div>
  </div>
  <div class="won-kpi-card is-highlight">
    <div class="won-kpi-value">31.7 ms</div>
    <div class="won-kpi-label">KATS Compile Time</div>
    <div class="won-kpi-sub">2.8× faster than GCC · 7.9× faster than Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-value">7.419 ms</div>
    <div class="won-kpi-label">array_sum_2m (WON C11)</div>
    <div class="won-kpi-sub">Faster than C11, Rust, and C++17</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-value">14,512 B</div>
    <div class="won-kpi-label">Stripped Binary (WON C11)</div>
    <div class="won-kpi-sub">0.519 ms startup · 31/31 golden tests</div>
  </div>
</div>

## Live Vertical Bar Charts (15-Trial Medians)

<div class="won-chart-grid">
  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title"><code>fib_30</code> — Recursive Compute (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">0.636</span><div class="won-vbar-fill is-kats" style="height:30.2%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.146</span><div class="won-vbar-fill" style="height:54.5%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.168</span><div class="won-vbar-fill" style="height:55.5%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.205</span><div class="won-vbar-fill is-c11" style="height:57.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">2.103</span><div class="won-vbar-fill is-rust" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl">C11</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl">Rust</span>
    </div>
    <div class="won-chart-foot">Python 3: <strong>70.095 ms</strong> (110× slower than WON KATS).</div>
  </div>

  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title"><code>array_sum_2m</code> — 2M <code>i64</code> Loop (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">7.419</span><div class="won-vbar-fill is-c11" style="height:59.2%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">7.714</span><div class="won-vbar-fill is-kats" style="height:61.6%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">7.933</span><div class="won-vbar-fill" style="height:63.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">8.109</span><div class="won-vbar-fill is-rust" style="height:64.7%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">12.524</span><div class="won-vbar-fill" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C11</span>
      <span class="won-vbar-lbl">Rust</span>
      <span class="won-vbar-lbl">C++17</span>
    </div>
    <div class="won-chart-foot">Python 3: <strong>91.684 ms</strong> (11.9× slower than WON KATS).</div>
  </div>

  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title"><code>fnv1a_5m</code> — 5M-Byte Hash (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">5.081</span><div class="won-vbar-fill" style="height:98.2%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.117</span><div class="won-vbar-fill is-kats" style="height:98.9%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.124</span><div class="won-vbar-fill is-rust" style="height:99.0%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.155</span><div class="won-vbar-fill is-c11" style="height:99.6%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.176</span><div class="won-vbar-fill" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">Rust</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl">C11</span>
    </div>
    <div class="won-chart-foot">Python 3: <strong>305.994 ms</strong> (59.8× slower than WON KATS).</div>
  </div>

  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title"><code>hashmap_100k</code> — 100K Insert + Lookup (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">4.521</span><div class="won-vbar-fill" style="height:28.5%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">4.808</span><div class="won-vbar-fill is-rust" style="height:30.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">6.239</span><div class="won-vbar-fill" style="height:39.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">6.694</span><div class="won-vbar-fill is-c11" style="height:42.1%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">7.682</span><div class="won-vbar-fill is-kats" style="height:48.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">15.889</span><div class="won-vbar-fill is-py" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl">Rust</span>
      <span class="won-vbar-lbl">C11</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">Py 3</span>
    </div>
    <div class="won-chart-foot">Pure-WON open-addressed <code>HashMap[i64, i64]</code> with zero C-intrinsic shortcuts.</div>
  </div>

  <div class="won-chart-card is-wide">
    <div class="won-chart-head">
      <div class="won-chart-title">Cold Compile Time (ms) — Single-File Native Build</div>
      <span class="won-chart-tag">2.8× faster than GCC · 7.9× faster than Rust</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">31.7 ms</span><div class="won-vbar-fill is-kats" style="height:6.6%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">88.9 ms</span><div class="won-vbar-fill" style="height:18.5%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">139.0 ms</span><div class="won-vbar-fill is-c11" style="height:28.9%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">249.8 ms</span><div class="won-vbar-fill is-rust" style="height:51.9%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">480.9 ms</span><div class="won-vbar-fill" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON KATS</span>
      <span class="won-vbar-lbl">C11 (GCC)</span>
      <span class="won-vbar-lbl is-won">WON C11</span>
      <span class="won-vbar-lbl">Rust (rustc)</span>
      <span class="won-vbar-lbl">C++17 (g++)</span>
    </div>
    <div class="won-chart-foot">KATS compiles directly to native assembly without invoking Clang, GCC, or LLVM for codegen.</div>
  </div>
</div>

## Full 15-Trial Results Table

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (C11 --release)** | 1.205 | 5.155 | 7.419 | 6.694 | 0.520 | 139.0 | 14,512 |
| **WON (KATS)** | 0.636 | 5.117 | 7.714 | 7.682 | 0.519 | 31.7 | 113,656 |
| **C (C11)** | 1.168 | 5.176 | 7.933 | 6.239 | 0.489 | 88.9 | 14,504 |
| **C++ (C++17)** | 1.146 | 5.081 | 12.524 | 4.521 | 0.509 | 480.9 | 18,792 |
| **Rust** | 2.103 | 5.124 | 8.109 | 4.808 | 0.672 | 249.8 | 355,816 |
| **Python 3** | 70.095 | 305.994 | 91.684 | 15.889 | 8.909 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).

Reproduce locally:

```bash
python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15 --write-report
```
