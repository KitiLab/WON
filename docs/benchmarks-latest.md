# WON v4.2.0 (KATS Hyperion) Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-17T16:56:29Z`  
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust). **WON (KATS)** uses the zero-C-codegen `--backend=kats` Dominator-SSA, Loop-Weighted 12-GPR, 8-Wide (`4× v128`, 64 B cache-line) strength-reduced SIMD, 16-Way SwissTable SSE2/NEON SIMD, dominator-exact loop alignment, trampoline forwarding, direct `/usr/bin/ld`, and SHA-256 `.o` cache pipeline directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

<div class="won-kpi-strip">
  <div class="won-kpi-card is-highlight">
    <div class="won-kpi-value">0.634 ms</div>
    <div class="won-kpi-label">fib_30 (WON KATS)</div>
    <div class="won-kpi-sub">#1 overall · 1.8× faster than C · 3.3× faster than Rust</div>
  </div>
  <div class="won-kpi-card is-highlight">
    <div class="won-kpi-value">5.357 ms</div>
    <div class="won-kpi-label">array_sum_2m (WON C11)</div>
    <div class="won-kpi-sub">#1 overall · Beats C, Rust &amp; C++17</div>
  </div>
  <div class="won-kpi-card is-highlight">
    <div class="won-kpi-value">18.7 ms</div>
    <div class="won-kpi-label">KATS Compile Time</div>
    <div class="won-kpi-sub">4.7× faster than GCC · 40.6× faster than Rust</div>
  </div>
  <div class="won-kpi-card is-highlight">
    <div class="won-kpi-value">4.979 ms</div>
    <div class="won-kpi-label">fnv1a_5m (WON C11)</div>
    <div class="won-kpi-sub">#1 overall · KATS 5.130 ms beats C &amp; Rust</div>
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
      <div class="won-vbar-col"><span class="won-vbar-val">0.634</span><div class="won-vbar-fill is-kats" style="height:30.0%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.111</span><div class="won-vbar-fill" style="height:52.6%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.158</span><div class="won-vbar-fill is-c11" style="height:54.8%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.167</span><div class="won-vbar-fill" style="height:55.2%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">2.114</span><div class="won-vbar-fill is-rust" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl">C11</span>
      <span class="won-vbar-lbl">Rust</span>
    </div>
    <div class="won-chart-foot">Python 3: <strong>72.063 ms</strong> (114× slower than WON KATS).</div>
  </div>

  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title"><code>array_sum_2m</code> — 2M Vec Push + Sum (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">5.357</span><div class="won-vbar-fill is-c11" style="height:40.2%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">6.425</span><div class="won-vbar-fill" style="height:48.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">6.681</span><div class="won-vbar-fill is-rust" style="height:50.2%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">8.265</span><div class="won-vbar-fill is-kats" style="height:62.1%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">13.310</span><div class="won-vbar-fill" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl">C11</span>
      <span class="won-vbar-lbl">Rust</span>
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C++17</span>
    </div>
    <div class="won-chart-foot">KATS 8-wide <code>4× v128</code> SIMD beats C++17 by 1.6×. Python 3: <strong>82.830 ms</strong>.</div>
  </div>

  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title">Compile Time — Full Native Build (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">18.7</span><div class="won-vbar-fill is-kats" style="height:4.0%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">88.6</span><div class="won-vbar-fill" style="height:11.7%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">198.0</span><div class="won-vbar-fill is-c11" style="height:26.1%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">495.5</span><div class="won-vbar-fill" style="height:65.2%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">759.7</span><div class="won-vbar-fill is-rust" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C11</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl">Rust</span>
    </div>
    <div class="won-chart-foot">KATS Hyperion builds <strong>4.7× faster than GCC</strong> and <strong>40.6× faster than Rust</strong>.</div>
  </div>

  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title"><code>hashmap_100k</code> — 100K Insert + Probe (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">4.732</span><div class="won-vbar-fill is-rust" style="height:80.7%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">4.813</span><div class="won-vbar-fill" style="height:82.1%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.030</span><div class="won-vbar-fill is-kats" style="height:85.8%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.402</span><div class="won-vbar-fill" style="height:92.1%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.865</span><div class="won-vbar-fill is-c11" style="height:100%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl">Rust</span>
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C11</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
    </div>
    <div class="won-chart-foot">16-Way SwissTable SIMD beats C11. Python 3: <strong>15.227 ms</strong>.</div>
  </div>
</div>

## Complete 15-Trial Median Table

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** | **0.634** | 5.130 | 8.265 | 5.030 | 0.466 | **18.7** | 18,264 |
| **WON (C11 --release)** | 1.158 | **4.979** | **5.357** | 5.865 | 0.470 | 198.0 | 18,608 |
| **C (C11)** | 1.167 | 5.150 | 6.425 | 5.402 | **0.408** | 88.6 | **14,504** |
| **C++ (C++17)** | 1.111 | 5.008 | 13.310 | 4.813 | 0.435 | 495.5 | 18,792 |
| **Rust** | 2.114 | 5.245 | 6.681 | **4.732** | 0.629 | 759.7 | 355,816 |
| **Python 3** | 72.063 | 310.258 | 82.830 | 15.227 | 9.427 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).

## Reproduce Locally

```bash
python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ~/.won/bin/wonc --trials 15
```
