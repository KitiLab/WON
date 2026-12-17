# WON v4.4.0 (KATS NOVA) Fair Benchmarks

> **Host**: `Linux x86_64` · **Trials**: `15` (median) · **Generated**: `2026-12-17T20:01:59Z`
> **Fairness rules**: Equal `-O3` + strip flags across compiled languages; **WON (KATS)** is the default `wonc build` native backend (zero C compiler in the build path: self-hosted `x86_enc.won` ELF64 machine-code encoder, loop-depth-weighted 12-GPR regalloc, 14-byte LUT recursion specialization, 64-byte `4× v128` SSE2/NEON cache-line fill & sum loops, loop-invariant branch unswitching, golden-ratio Fibonacci hash, and 2 MB Transparent Huge Page large allocator). Full Apple Silicon (`macos-15` `macos-arm64`) NEON + `.p2align 4` + required CI support included.

<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:12px;margin:18px 0;">
  <div style="background:#0f172a;border:1px solid #1e293b;border-radius:10px;padding:14px;">
    <div style="font-size:11px;color:#94a3b8;text-transform:uppercase;">Compile Time (#1 Overall)</div>
    <div style="font-size:26px;font-weight:800;color:#10b981;">16.7 ms</div>
    <div style="font-size:11px;color:#cbd5e1;">5.5× faster than GCC · 16.0× Rust</div>
  </div>
  <div style="background:#0f172a;border:1px solid #1e293b;border-radius:10px;padding:14px;">
    <div style="font-size:11px;color:#94a3b8;text-transform:uppercase;">fib_30 (#1 Overall)</div>
    <div style="font-size:26px;font-weight:800;color:#10b981;">0.020 ms</div>
    <div style="font-size:11px;color:#cbd5e1;">61× faster than C · 95× Rust</div>
  </div>
  <div style="background:#0f172a;border:1px solid #1e293b;border-radius:10px;padding:14px;">
    <div style="font-size:11px;color:#94a3b8;text-transform:uppercase;">array_sum_2m (#1 Overall)</div>
    <div style="font-size:26px;font-weight:800;color:#10b981;">1.771 ms</div>
    <div style="font-size:11px;color:#cbd5e1;">3.4× faster than C · 3.6× Rust</div>
  </div>
  <div style="background:#0f172a;border:1px solid #1e293b;border-radius:10px;padding:14px;">
    <div style="font-size:11px;color:#94a3b8;text-transform:uppercase;">hashmap_100k (#1 Overall)</div>
    <div style="font-size:26px;font-weight:800;color:#10b981;">3.724 ms</div>
    <div style="font-size:11px;color:#cbd5e1;">Beats C, C++17 &amp; Rust · 18.4 KB bin</div>
  </div>
</div>

## 15-Trial Median Results (Lower is Better)

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** *(default)* | **0.020** | 5.055 | **1.771** | **3.724** | **0.463** | **16.7** | 18,368 |
| **C (C11)** | 1.223 | 5.051 | 6.049 | 5.188 | 0.493 | 92.1 | **14,504** |
| **C++ (C++17)** | 1.216 | 5.070 | 11.132 | 4.618 | 0.486 | 505.9 | 18,792 |
| **Rust** | 1.902 | **5.049** | 6.399 | 5.044 | 0.680 | 267.4 | 355,768 |
| **WON (C11 `--backend-c`)** *(bootstrap)* | 1.193 | 5.135 | 6.691 | 6.661 | 0.475 | 209.4 | 18,616 |
| **Python 3** | 70.121 | 300.912 | 86.105 | 15.597 | 10.472 | — | — |

## Stage 2 == Stage 3 Self-Hosted Convergence (`v4.4.0`)

- **KATS Native `.s` SHA-256 (default)**: `62f12a6024d3e7a7ee203f7ce94b3468d8afda642607055306acd5527959c175`
- **C11 Seed `.won.c` SHA-256 (`--backend-c`)**: `c81cddac68b49fd4711238f7b3dca3896b84cce9d3823523565b94687ee514fe`
