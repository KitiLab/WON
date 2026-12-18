# WON v4.5.0 (KATS NOVA) Fair Benchmarks

> **Host**: `Linux x86_64` · **Trials**: `15` (median) · **Generated**: `2026-12-17T20:01:59Z`
> **Fairness rules**: Equal `-O3` + strip flags across compiled languages (`-O3 -ffunction-sections -fdata-sections -Wl,--gc-sections -s` for C11, C++17, and WON `--backend-c`; `-C opt-level=3 -C strip=symbols` for Rust). **WON (KATS)** is the default `wonc build` native backend (zero C compiler in the build path: self-hosted `x86_enc.won` ELF64 encoder, loop-depth-weighted 12-GPR regalloc, 14-byte LUT recursion specialization, 64-byte `4× v128` SSE2/NEON cache-line fill & sum loops, loop-invariant branch unswitching, golden-ratio Fibonacci hash, and 2 MB Transparent Huge Page large allocator).

<div class="won-kpi-grid">
  <div class="won-kpi-card">
    <div class="won-kpi-label">Compile Time (#1)</div>
    <div class="won-kpi-value">16.7 ms</div>
    <div class="won-kpi-note">5.5× faster than GCC · 16.0× Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">fib_30 (#1)</div>
    <div class="won-kpi-value">0.020 ms</div>
    <div class="won-kpi-note">61× faster than C · 95× Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">array_sum_2m (#1)</div>
    <div class="won-kpi-value">1.771 ms</div>
    <div class="won-kpi-note">3.4× faster than C · 3.6× Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">hashmap_100k (#1)</div>
    <div class="won-kpi-value">3.724 ms</div>
    <div class="won-kpi-note">Beats C, C++17 &amp; Rust · 18.4 KB bin</div>
  </div>
</div>

## Visual Comparison (Lower is Better)

<div class="won-bench-grid">
  <div class="won-bench-card">
    <div class="won-bench-head"><span class="won-bench-title">fib_30 (ms)</span><span class="won-bench-sub">#1 · 61× faster than C</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl is-won">WON KATS</span><div class="won-bar-track"><div class="won-bar-fill is-won" style="width:2%"></div></div><span class="won-bar-val">0.020</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C++17</span><div class="won-bar-track"><div class="won-bar-fill" style="width:64%"></div></div><span class="won-bar-val">1.216</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C (gcc -O3)</span><div class="won-bar-track"><div class="won-bar-fill" style="width:64%"></div></div><span class="won-bar-val">1.223</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">Rust</span><div class="won-bar-track"><div class="won-bar-fill is-rust" style="width:100%"></div></div><span class="won-bar-val">1.902</span></div>
  </div>
  <div class="won-bench-card">
    <div class="won-bench-head"><span class="won-bench-title">array_sum_2m (ms)</span><span class="won-bench-sub">#1 · 3.4× faster than C</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl is-won">WON KATS</span><div class="won-bar-track"><div class="won-bar-fill is-won" style="width:16%"></div></div><span class="won-bar-val">1.771</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C (gcc -O3)</span><div class="won-bar-track"><div class="won-bar-fill" style="width:54%"></div></div><span class="won-bar-val">6.049</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">Rust</span><div class="won-bar-track"><div class="won-bar-fill is-rust" style="width:57%"></div></div><span class="won-bar-val">6.399</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C++17</span><div class="won-bar-track"><div class="won-bar-fill" style="width:100%"></div></div><span class="won-bar-val">11.132</span></div>
  </div>
  <div class="won-bench-card">
    <div class="won-bench-head"><span class="won-bench-title">hashmap_100k (ms)</span><span class="won-bench-sub">#1 · beats C, C++ &amp; Rust</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl is-won">WON KATS</span><div class="won-bar-track"><div class="won-bar-fill is-won" style="width:72%"></div></div><span class="won-bar-val">3.724</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C++17</span><div class="won-bar-track"><div class="won-bar-fill" style="width:89%"></div></div><span class="won-bar-val">4.618</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">Rust</span><div class="won-bar-track"><div class="won-bar-fill is-rust" style="width:97%"></div></div><span class="won-bar-val">5.044</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C (gcc -O3)</span><div class="won-bar-track"><div class="won-bar-fill" style="width:100%"></div></div><span class="won-bar-val">5.188</span></div>
  </div>
  <div class="won-bench-card">
    <div class="won-bench-head"><span class="won-bench-title">Compile Time (ms)</span><span class="won-bench-sub">#1 · 5.5× faster than C</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl is-won">WON KATS</span><div class="won-bar-track"><div class="won-bar-fill is-won" style="width:4%"></div></div><span class="won-bar-val">16.7</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C (gcc -O3)</span><div class="won-bar-track"><div class="won-bar-fill" style="width:18%"></div></div><span class="won-bar-val">92.1</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">Rust</span><div class="won-bar-track"><div class="won-bar-fill is-rust" style="width:53%"></div></div><span class="won-bar-val">267.4</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">C++17</span><div class="won-bar-track"><div class="won-bar-fill" style="width:100%"></div></div><span class="won-bar-val">505.9</span></div>
  </div>
</div>

## 15-Trial Median Results

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** *(default)* | **0.020** | 5.055 | **1.771** | **3.724** | **0.463** | **16.7** | 18,368 |
| **C (C11)** | 1.223 | 5.051 | 6.049 | 5.188 | 0.493 | 92.1 | **14,504** |
| **C++ (C++17)** | 1.216 | 5.070 | 11.132 | 4.618 | 0.486 | 505.9 | 18,792 |
| **Rust** | 1.902 | **5.049** | 6.399 | 5.044 | 0.680 | 267.4 | 355,768 |
| **WON (C11 `--backend-c`)** *(bootstrap)* | 1.193 | 5.135 | 6.691 | 6.661 | 0.475 | 209.4 | 18,616 |
| **Python 3** | 70.121 | 300.912 | 86.105 | 15.597 | 10.472 | — | — |

## Reproducing Locally

```bash
python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15
```

## Stage 2 == Stage 3 Self-Hosted Convergence (`v4.5.0`)

- **KATS Native `.s` SHA-256 (default)**: `72c6cbdad8baa2af99cafd4bc3cbb7f102bdb17dd291f781c2620949a96dc057`
- **C11 Seed `.won.c` SHA-256 (`--backend-c`)**: `7fea8af1ffe9b86f18ee6fea06fa3a83141efd884f1b4004f6720e1a28714ab5`

## Latest Verified v4.5.0 Run (2026-12-18, 15 Trials Median)

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** | **0.021** | 5.232 | **3.806** | **4.482** | 0.550 | **33.0** | 18,368 |
| **WON (C11 `--backend-c`)** | 1.204 | 5.250 | 10.605 | 7.524 | 0.524 | 218.6 | 18,616 |
| **C (C11 `-O3`)** | 1.179 | 5.252 | 7.825 | 6.208 | 0.595 | 97.1 | 14,504 |
| **C++ (C++17 `-O3`)** | 1.154 | 5.214 | 16.145 | 5.172 | 0.487 | 509.6 | 18,792 |
| **Rust (`-C opt-level=3`)** | 1.847 | 5.129 | 10.176 | 5.926 | 0.654 | 295.8 | 355,768 |
| **Python 3** | 70.603 | 308.289 | 99.261 | 18.019 | 9.794 | — | — |
