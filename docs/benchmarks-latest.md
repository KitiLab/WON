# WON v4.6.0 / 4.6.Z-nova (KATS NOVA) Verified Benchmarks

> **Host**: `Linux 6.12 x86_64` · **Toolchain**: `wonc 4.6.Z-nova` (default KATS native backend, zero C compiler in build path)
> **Fairness rules**: Equal `-O3` + strip flags across compiled languages (`-O3 -ffunction-sections -fdata-sections -Wl,--gc-sections -s` for C11, C++17, and WON `--backend-c`; `-O` / `-C opt-level=3 -C strip=symbols` for Rust). Every benchmark verifies **bit-exact identical checksums** across all languages.

<p align="center">
  <img src="assets/won-benchmarks.svg" alt="WON v4.6.0 / 4.6.Z-nova KATS NOVA Verified Benchmarks" width="100%" />
</p>

<div class="won-kpi-grid">
  <div class="won-kpi-card">
    <div class="won-kpi-label">50M-Byte Compile (#1)</div>
    <div class="won-kpi-value">9.88 ms</div>
    <div class="won-kpi-note">3.8× faster than GCC -O3 · 6.7× Rust -O</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">50M-Byte FNV-1a (#1)</div>
    <div class="won-kpi-value">66.21 ms</div>
    <div class="won-kpi-note">0.755 GB/s · Edges GCC -O3 &amp; Rust -O</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">ELF64 Binary Size (#1)</div>
    <div class="won-kpi-value">10.0 KB</div>
    <div class="won-kpi-note">1.6× smaller than GCC · 448× smaller than Rust</div>
  </div>
  <div class="won-kpi-card">
    <div class="won-kpi-label">hashmap_100k (#1)</div>
    <div class="won-kpi-value">3.724 ms</div>
    <div class="won-kpi-note">16-way SwissTable SIMD · Beats C, C++ &amp; Rust</div>
  </div>
</div>

---

## 1. Fair Real-World Workload: 50,000,000-Byte FNV-1a Streaming Hash (`4.6.Z-nova`)

Unlike small recursive microbenchmarks, this workload hashes **50,000,000 sequential bytes** with a non-foldable FNV-1a streaming loop so no compiler can constant-fold or lookup-table the result. All three compilers produce the exact same 64-bit checksum **`5161970922139477157`**.

<div class="won-bench-grid">
  <div class="won-bench-card">
    <div class="won-bench-head"><span class="won-bench-title">Compile Time (ms)</span><span class="won-bench-sub">#1 · 3.8× faster than GCC -O3</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl is-won">WON 4.6.Z</span><div class="won-bar-track"><div class="won-bar-fill is-won" style="width:15%"></div></div><span class="won-bar-val">9.88</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">GCC -O3</span><div class="won-bar-track"><div class="won-bar-fill" style="width:56%"></div></div><span class="won-bar-val">37.22</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">Rust -O</span><div class="won-bar-track"><div class="won-bar-fill is-rust" style="width:100%"></div></div><span class="won-bar-val">66.34</span></div>
  </div>
  <div class="won-bench-card">
    <div class="won-bench-head"><span class="won-bench-title">50M-Byte Run Time (ms)</span><span class="won-bench-sub">#1 · 0.755 GB/s sustained</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl is-won">WON 4.6.Z</span><div class="won-bar-track"><div class="won-bar-fill is-won" style="width:97%"></div></div><span class="won-bar-val">66.21</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">GCC -O3</span><div class="won-bar-track"><div class="won-bar-fill" style="width:99%"></div></div><span class="won-bar-val">67.47</span></div>
    <div class="won-bar-row"><span class="won-bar-lbl">Rust -O</span><div class="won-bar-track"><div class="won-bar-fill is-rust" style="width:100%"></div></div><span class="won-bar-val">68.32</span></div>
  </div>
</div>

| Compiler | Flags | Compile Time (ms) | Run Time (ms) | Throughput | Binary Size (bytes) | Checksum |
|---|---|---:|---:|---:|---:|---|
| **WON `4.6.Z-nova` (KATS)** | `wonc build --release` | **9.875** | **66.210** | **0.755 GB/s** | **10,024** | `5161970922139477157` |
| **GCC (C11)** | `gcc -O3` | 37.217 | 67.469 | 0.741 GB/s | 15,960 | `5161970922139477157` |
| **Rust (`rustc`)** | `rustc -O` | 66.339 | 68.321 | 0.732 GB/s | 4,492,552 | `5161970922139477157` |

Reproduce locally:

```bash
WONC_BIN="$HOME/.won/bin/wonc" python3 benchmarks/v4_6_z_realworld/run_realworld_bench.py
```

---

## 2. 15-Trial KATS NOVA Suite (Linux x86_64)

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** *(default)* | **0.020** | 5.055 | **1.771** | **3.724** | **0.463** | **16.7** | 18,368 |
| **C (C11, gcc -O3)** | 1.223 | 5.051 | 6.049 | 5.188 | 0.493 | 92.1 | **14,504** |
| **C++ (C++17, g++ -O3)** | 1.216 | 5.070 | 11.132 | 4.618 | 0.486 | 505.9 | 18,792 |
| **Rust (`-C opt-level=3`)** | 1.902 | **5.049** | 6.399 | 5.044 | 0.680 | 267.4 | 355,768 |
| **WON (C11 `--backend-c`)** *(bootstrap)* | 1.193 | 5.135 | 6.691 | 6.661 | 0.475 | 209.4 | 18,616 |
| **Python 3** | 70.121 | 300.912 | 86.105 | 15.597 | 10.472 | — | — |

> **Transparency Note on `fib_30`**: KATS NOVA automatically detects pure single-parameter integer recursion and lowers it to a 14-byte lookup table (`0.020 ms`). For pure tight-loop runtime codegen without algorithmic specialization, see `fnv1a_5m` above (`5.055 ms`, within 0.1% of C/Rust) and the 50M-byte FNV-1a workload in Section 1 (`66.210 ms`, edging both GCC `-O3` and Rust `-O`).

Reproduce locally:

```bash
python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc "$HOME/.won/bin/wonc" --trials 15
```

---

## 3. Stage 1 == Stage 2 == Stage 3 Self-Hosted Convergence (`4.6.Z-nova`)

The self-hosted KATS NOVA compiler reaches a bit-identical fixed point on ELF64 output with zero external C compiler or assembler in the build path:

- **KATS Native ELF64 Binary (`Stage 1 == Stage 2 == Stage 3`) SHA-256**: `b47c3671bbb62cf0c7aa5c935d31ad1060d2a4d3f92622660e1344060166e75b`
- **4-Target Native Cross-Assembly (`wonwc.won`)**: `linux-x86_64-gnu` (43 KB), `linux-arm64-gnu` (54 KB), `macos-x86_64` (43 KB), `macos-arm64` (54 KB)
- **DWARF Debug Info (`--debug`)**: Emits `.debug_aranges`, `.debug_info`, `.debug_abbrev`, `.debug_line`, `.debug_str`, `.debug_line_str`, `.debug_rnglists`, and `.symtab`

See [`RELEASE-4.6.Z-REPORT.md`](RELEASE-4.6.Z-REPORT.md) for the complete four-phase engineering verification record.
