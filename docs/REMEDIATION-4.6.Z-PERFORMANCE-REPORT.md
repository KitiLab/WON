# WON 4.6.Z Performance & Optimization Report

**Environment:** Linux `x86_64` (Kernel `6.12.105+`, Intel Xeon Platinum 8481C, hardware MPK/PKU enabled)  
**Compiler:** Stage 3 converged KATS NOVA ELF64 `wonc` (`4.6.Z-nova`, SHA-256 `05088f5130bfe6eef20c6ebe48ff1e27ba5e36ccc1b10c4e1e5ca01eaa307220`)

## 1. Regex Engine Optimization (`std/text/regex.won`)

While remediating `MED-05` (per-position NFA step-budget reset to fix false negatives on >100 KB inputs), we added an O(1) `literal_first_byte()` prefilter loop to `find_start()` so non-anchored patterns beginning with a literal byte scan directly to candidate offsets before invoking the NFA matcher.

| Benchmark Workload | Before (Baseline `4.6.Z`) | After (Remediated `4.6.Z`) | Delta / Outcome |
|---|---:|---:|---|
| `regex::is_match("NEEDLE", 80 KB haystack)` × 200 iterations (median) | 428.26 ms | **71.28 ms** | **6.01x faster** |
| `regex::is_match("NEEDLE", 150 KB haystack)` × 1 iteration | Failed (`rc=1`, false negative) | **2.76 ms** (`rc=0`, match found) | Correctness restored + sub-3 ms |

## 2. Compiler & Cold Bootstrap Timings

Measured with the Stage 3 converged KATS NOVA compiler after adding `CRIT-01` borrow scope-escape checks, `HIGH-01` parser progress guards, `MED-01` enum cycle detection, and `MED-03` C11 safe arithmetic helpers:

| Operation | Measured Time | Notes |
|---|---:|---|
| Hello-world `wonc build --release` (KATS NOVA ELF64, 5-run median) | **10.84 ms** | Runs: 12.24, 12.21, 10.15, 10.84, 9.95 ms |
| Native `won` CLI self-build (`compiler/won/main.won` -> 223,488 B ELF64) | **618 ms** | Zero Python/Go runtime |
| Stage 0 cold seed compile (`cc -std=c11 -O2 bootstrap/seed/wonc.won.c`) | **24.83 s** | C11 bootstrap seed |
| Stage 1 (`wonc_s0` -> `wonc_s1` KATS NOVA ELF64) | **29.72 s** | Self-hosted compile |
| Stage 2 (`wonc_s1` -> `wonc_s2` KATS NOVA ELF64) | **66.33 s** | Bit-identical to Stage 1 |
| Stage 3 (`wonc_s2` -> `wonc_s3` KATS NOVA ELF64) | **64.80 s** | Bit-identical to Stage 1 & Stage 2 |

## 3. Silicon Seal Hardware Latency (`std/runtime/won_rt.h`)

Measured by `tools/test_silicon_seal.sh` after `HIGH-04` and `MED-02` hardening (per-thread PKU `WRPKRU` + `sysconf(_SC_PAGESIZE)` + fail-closed `mprotect`):

| Primitive | Measured Latency | Notes |
|---|---:|---|
| `SecretVault` hardware MPK/PKU unlock+lock (`WRPKRU`) | **34.1 ns/op** | Zero syscalls, per-thread safe |
| `mprotect` software fallback baseline | **1,429.9 ns/op** | **42.0x** slower than hardware PKU |
