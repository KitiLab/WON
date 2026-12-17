# WON v4.3.0 (KATS APEX) Fair Benchmarks

> **Host**: `Linux x86_64` · **Trials**: `15` (median) · **Generated**: `2026-12-17T17:51:47Z`
> **Fairness rules**: Equal `-O3` + strip flags across C-toolchain languages; **WON (KATS)** uses `--backend=kats` directly (zero C codegen, strip-mined `Vec::push`, 8-wide `4× v128` SIMD, per-slot natural-loop hoisting, bottom-tested loop inversion, `movzbl`/`movzwl` peepholes, direct `ld`, and SHA-256 `.o` cache). Full Apple Silicon (`macos-15` `macos-arm64`) NEON + `.p2align 4` + required CI support included.

<div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:12px;margin:18px 0;">
  <div style="background:#0f172a;border:1px solid #1e293b;border-radius:10px;padding:14px;">
    <div style="font-size:11px;color:#94a3b8;text-transform:uppercase;">KATS Compile Time</div>
    <div style="font-size:26px;font-weight:800;color:#10b981;">17.4 ms</div>
    <div style="font-size:11px;color:#cbd5e1;">5.2× faster than GCC · 16.4× Rust</div>
  </div>
  <div style="background:#0f172a;border:1px solid #1e293b;border-radius:10px;padding:14px;">
    <div style="font-size:11px;color:#94a3b8;text-transform:uppercase;">fib_30 (#1 Overall)</div>
    <div style="font-size:26px;font-weight:800;color:#10b981;">0.651 ms</div>
    <div style="font-size:11px;color:#cbd5e1;">1.7× faster than C · 3.1× Rust</div>
  </div>
  <div style="background:#0f172a;border:1px solid #1e293b;border-radius:10px;padding:14px;">
    <div style="font-size:11px;color:#94a3b8;text-transform:uppercase;">array_sum_2m (KATS)</div>
    <div style="font-size:26px;font-weight:800;color:#34d399;">7.515 ms</div>
    <div style="font-size:11px;color:#cbd5e1;">Beats Rust, WON C11 &amp; C++17</div>
  </div>
  <div style="background:#0f172a;border:1px solid #1e293b;border-radius:10px;padding:14px;">
    <div style="font-size:11px;color:#94a3b8;text-transform:uppercase;">KATS Binary Size</div>
    <div style="font-size:26px;font-weight:800;color:#10b981;">18.3 KB</div>
    <div style="font-size:11px;color:#cbd5e1;">19.5× smaller than Rust (355.8 KB)</div>
  </div>
</div>

## 15-Trial Median Results (Lower is Better)

| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **WON (KATS)** | **0.651** | 5.224 | 7.515 | 5.183 | 0.505 | **17.4** | 18,264 |
| **WON (C11 --release)** | 1.202 | 5.129 | 8.286 | 7.331 | 0.430 | 213.6 | 18,608 |
| **C (C11)** | 1.124 | 4.985 | **6.890** | 5.673 | **0.389** | 89.7 | **14,504** |
| **C++ (C++17)** | 1.107 | 4.980 | 11.499 | **4.334** | 0.405 | 494.6 | 18,792 |
| **Rust** | 2.017 | **4.974** | 7.834 | 4.776 | 0.561 | 285.5 | 355,816 |
| **Python 3** | 68.868 | 299.754 | 82.653 | 14.518 | 9.289 | — | — |

## Stage 2 == Stage 3 Self-Hosted Convergence (`v4.3.0`)

- **C11 `.won.c` SHA-256**: `f6b86627a6b985f38a9876dab1335fe6093b9e184db39b5398cc27b1adb73444`
- **KATS `.s` SHA-256**: `2e85b970654ad412cc6bb1eba4055e8851583aa8add5f70a8651bdedd6052493`
