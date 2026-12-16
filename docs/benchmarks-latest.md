<!-- Auto-synced from benchmarks/v1_5_suite/results.json by tools/sync_docs_site.py -->

# WON v4.0.1 (AETHER Turbo) Fair Benchmark Report

> **Host**: `Linux x86_64` | **Trials**: `15` (median) | **Generated**: `2026-12-16T21:55:06Z`  
> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust; `-OReleaseFast -fstrip` for Zig; `-ldflags="-s -w"` for Go). **WON (KATS)** uses the zero-C-codegen `--backend=kats` Dominator-SSA + SIMD native optimizer directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).

<div class="won-kpi-strip">
  <div class="won-kpi-card is-highlight">
    <div class="won-kpi-value">0.619 ms</div>
    <div class="won-kpi-label">fib_30 (WON KATS)</div>
    <div class="won-kpi-sub">1.9× faster than C · 3.4× faster than Rust</div>
  </div>
  <div class="won-kpi-card is-highlight">
    <div class="won-kpi-value">4.494 ms</div>
    <div class="won-kpi-label">hashmap_100k (WON KATS)</div>
    <div class="won-kpi-sub">16-Way SwissTable SIMD · Beats C &amp; Rust</div>
  </div>
  <div class="won-kpi-card is-highlight">
    <div class="won-kpi-value">28.5 ms</div>
    <div class="won-kpi-label">KATS Compile Time</div>
    <div class="won-kpi-sub">3.1× faster than GCC · 8.7× faster than Rust</div>
  </div>
  <div class="won-kpi-card is-highlight">
    <div class="won-kpi-value">14,168 B</div>
    <div class="won-kpi-label">Stripped Binary (WON KATS)</div>
    <div class="won-kpi-sub">Smaller than C (14,504 B) · 25.1× smaller than Rust</div>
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
      <div class="won-vbar-col"><span class="won-vbar-val">0.619</span><div class="won-vbar-fill is-kats" style="height:29.4%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.117</span><div class="won-vbar-fill" style="height:53.1%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.164</span><div class="won-vbar-fill" style="height:55.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">1.204</span><div class="won-vbar-fill is-c11" style="height:57.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">2.103</span><div class="won-vbar-fill is-rust" style="height:100.0%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl">C</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl">Rust</span>
    </div>
    <div class="won-chart-foot">Python 3: <strong>71.245 ms</strong> (115.1× slower than WON KATS).</div>
  </div>
  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title"><code>fnv1a_5m</code> — 5M-Byte Hash (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">4.985</span><div class="won-vbar-fill" style="height:95.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.092</span><div class="won-vbar-fill" style="height:97.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.098</span><div class="won-vbar-fill is-c11" style="height:97.4%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.219</span><div class="won-vbar-fill is-kats" style="height:99.8%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.232</span><div class="won-vbar-fill is-rust" style="height:100.0%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl">C</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">Rust</span>
    </div>
    <div class="won-chart-foot">Python 3: <strong>311.379 ms</strong> (59.7× slower than WON KATS).</div>
  </div>
  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title"><code>array_sum_2m</code> — 2M-Element Vec Sum (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">6.465</span><div class="won-vbar-fill" style="height:55.9%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">7.382</span><div class="won-vbar-fill is-rust" style="height:63.9%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">7.973</span><div class="won-vbar-fill is-c11" style="height:69.0%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">8.781</span><div class="won-vbar-fill is-kats" style="height:76.0%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">11.559</span><div class="won-vbar-fill" style="height:100.0%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl">C</span>
      <span class="won-vbar-lbl">Rust</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C++17</span>
    </div>
    <div class="won-chart-foot">Python 3: <strong>85.087 ms</strong> (9.7× slower than WON KATS).</div>
  </div>
  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title"><code>hashmap_100k</code> — 100K Insert + Lookup (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">4.342</span><div class="won-vbar-fill" style="height:58.8%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">4.494</span><div class="won-vbar-fill is-kats" style="height:60.9%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">4.795</span><div class="won-vbar-fill is-rust" style="height:65.0%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">5.540</span><div class="won-vbar-fill" style="height:75.0%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">7.382</span><div class="won-vbar-fill is-c11" style="height:100.0%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">Rust</span>
      <span class="won-vbar-lbl">C</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
    </div>
    <div class="won-chart-foot">Pure-WON 16-way SwissTable SIMD <code>HashMap[i64, i64]</code> — <strong>19% faster than C</strong> and <strong>6% faster than Rust</strong>. Python 3: <strong>14.627 ms</strong> (3.3× slower than WON KATS).</div>
  </div>
  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title">Startup — Minimal Program (ms)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">0.468</span><div class="won-vbar-fill" style="height:64.7%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">0.512</span><div class="won-vbar-fill" style="height:70.8%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">0.560</span><div class="won-vbar-fill is-c11" style="height:77.5%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">0.587</span><div class="won-vbar-fill is-kats" style="height:81.2%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">0.723</span><div class="won-vbar-fill is-rust" style="height:100.0%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl">C</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">Rust</span>
    </div>
    <div class="won-chart-foot">Python 3: <strong>9.077 ms</strong> (15.5× slower than WON KATS).</div>
  </div>
  <div class="won-chart-card">
    <div class="won-chart-head">
      <div class="won-chart-title">Stripped Binary Size (KB)</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">14.2</span><div class="won-vbar-fill is-kats" style="height:4.0%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">14.5</span><div class="won-vbar-fill" style="height:4.1%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">18.6</span><div class="won-vbar-fill is-c11" style="height:5.2%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">18.8</span><div class="won-vbar-fill" style="height:5.3%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">355.8</span><div class="won-vbar-fill is-rust" style="height:100.0%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl">C++17</span>
      <span class="won-vbar-lbl">Rust</span>
    </div>
    <div class="won-chart-foot">Dead-function tree-shaking + section GC makes WON KATS <strong>smaller than C</strong> and <strong>25.1× smaller than Rust</strong>.</div>
  </div>
  <div class="won-chart-card is-wide">
    <div class="won-chart-head">
      <div class="won-chart-title">Cold Compile Time (ms) — Single-File Native Build</div>
      <span class="won-chart-tag">Lower is better</span>
    </div>
    <div class="won-vbars">
      <div class="won-vbar-col"><span class="won-vbar-val">28.5 ms</span><div class="won-vbar-fill is-kats" style="height:5.9%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">89.5 ms</span><div class="won-vbar-fill" style="height:18.4%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">196.6 ms</span><div class="won-vbar-fill is-c11" style="height:40.4%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">249.1 ms</span><div class="won-vbar-fill is-rust" style="height:51.2%"></div></div>
      <div class="won-vbar-col"><span class="won-vbar-val">486.1 ms</span><div class="won-vbar-fill" style="height:100.0%"></div></div>
    </div>
    <div class="won-vbar-labels">
      <span class="won-vbar-lbl is-won">WON<br>KATS</span>
      <span class="won-vbar-lbl">C</span>
      <span class="won-vbar-lbl is-won">WON<br>C11</span>
      <span class="won-vbar-lbl">Rust</span>
      <span class="won-vbar-lbl">C++17</span>
    </div>
    <div class="won-chart-foot">KATS compiles directly to native assembly and links via direct fast linker (<code>mold</code>/<code>ld.lld</code>/<code>ld.gold</code> on Linux, shim-free <code>ld</code> on macOS).</div>
  </div>
</div>

## Full 15-Trial Results Table

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** | **0.619** | 5.219 | 8.781 | 4.494 | 0.587 | **28.5** | **14,168** |
| **WON (C11 --release)** | 1.204 | 5.098 | 7.973 | 7.382 | 0.560 | 196.6 | 18,608 |
| **C (C11)** | 1.164 | 5.092 | **6.465** | 5.540 | 0.512 | 89.5 | 14,504 |
| **C++ (C++17)** | 1.117 | **4.985** | 11.559 | **4.342** | **0.468** | 486.1 | 18,792 |
| **Rust** | 2.103 | 5.232 | 7.382 | 4.795 | 0.723 | 249.1 | 355,816 |
| **Python 3** | 71.245 | 311.379 | 85.087 | 14.627 | 9.077 | — | — |

All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).

Reproduce locally:

```bash
python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15 --write-report
```
