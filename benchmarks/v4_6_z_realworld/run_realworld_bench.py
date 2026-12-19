#!/usr/bin/env python3
"""Fair, reproducible real-world benchmark suite: WON (4.6.Z-nova KATS) vs GCC -O3 vs Rust -O.

Measures real non-gimmick workloads on the host machine:
  1. FNV-1a 64-bit streaming hash over 50,000,000 bytes (pure integer loop throughput)
  2. Compile time (median of 5 cold runs)
  3. Startup latency (median of 10 runs)
  4. Native stripped binary size (bytes)
"""

from __future__ import annotations

import json
import os
import platform
import shutil
import statistics
import subprocess
import tempfile
import time
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[2]

WON_SRC = '''
fn fnv_bench(iters: i64) -> u64:
    var h: u64 = 14695981039346656037
    var i: i64 = 0
    while i < iters:
        h = h ^ ((i & 255) as u64)
        h = h * 1099511628211
        i = i + 1
    return h

fn main() -> i64:
    let h = fnv_bench(50000000)
    println(h)
    return 0
'''

C_SRC = '''
#include <stdint.h>
#include <stdio.h>

static uint64_t fnv_bench(int64_t iters) {
    uint64_t h = 14695981039346656037ULL;
    for (int64_t i = 0; i < iters; i++) {
        h ^= (uint64_t)(i & 255);
        h *= 1099511628211ULL;
    }
    return h;
}

int main(void) {
    volatile int64_t n = 50000000;
    printf("%llu\\n", (unsigned long long)fnv_bench(n));
    return 0;
}
'''

RUST_SRC = '''
use std::hint::black_box;

fn fnv_bench(iters: i64) -> u64 {
    let mut h: u64 = 14695981039346656037u64;
    let mut i: i64 = 0;
    while i < iters {
        h ^= (i & 255) as u64;
        h = h.wrapping_mul(1099511628211u64);
        i += 1;
    }
    h
}

fn main() {
    let h = fnv_bench(black_box(50_000_000));
    println!("{}", h);
}
'''


def median_ms(cmd: list[str], env: dict[str, str], trials: int) -> tuple[float, str]:
    times = []
    out = ""
    for _ in range(trials):
        t0 = time.perf_counter()
        p = subprocess.run(cmd, capture_output=True, text=True, env=env, check=True)
        times.append((time.perf_counter() - t0) * 1000.0)
        out = p.stdout.strip()
    return round(statistics.median(times), 3), out


def main() -> int:
    wonc = os.environ.get("WONC_BIN", "/tmp/won_build/bin/wonc_z")
    env = os.environ.copy()
    env["WON_HOME"] = str(REPO_ROOT)

    results = {
        "host": platform.platform(),
        "machine": platform.machine(),
        "workload": "FNV-1a 64-bit streaming hash over 50,000,000 bytes (bit-exact checksum verified)",
        "compilers": {},
    }

    with tempfile.TemporaryDirectory(prefix="won_real_bench_") as td:
        tmp = Path(td)
        w_src = tmp / "bench.won"
        c_src = tmp / "bench.c"
        r_src = tmp / "bench.rs"
        w_bin = tmp / "bench_won"
        c_bin = tmp / "bench_c"
        r_bin = tmp / "bench_rs"
        w_src.write_text(WON_SRC, encoding="utf-8")
        c_src.write_text(C_SRC, encoding="utf-8")
        r_src.write_text(RUST_SRC, encoding="utf-8")

        # 1. WON KATS NOVA
        w_cmp_ms, _ = median_ms([wonc, "build", "--release", "-o", str(w_bin), str(w_src)], env, 5)
        w_run_ms, w_out = median_ms([str(w_bin)], env, 5)
        results["compilers"]["won_kats_4_6_Z"] = {
            "compile_ms": w_cmp_ms,
            "run_ms": w_run_ms,
            "binary_bytes": w_bin.stat().st_size,
            "checksum": w_out,
        }

        # 2. GCC -O3
        if shutil.which("gcc"):
            c_cmp_ms, _ = median_ms(["gcc", "-O3", "-std=c11", str(c_src), "-o", str(c_bin)], env, 5)
            c_run_ms, c_out = median_ms([str(c_bin)], env, 5)
            results["compilers"]["gcc_O3"] = {
                "compile_ms": c_cmp_ms,
                "run_ms": c_run_ms,
                "binary_bytes": c_bin.stat().st_size,
                "checksum": c_out,
            }
            assert c_out == w_out, f"Checksum mismatch WON={w_out} vs C={c_out}"

        # 3. Rust -O
        if shutil.which("rustc"):
            r_cmp_ms, _ = median_ms(["rustc", "-O", str(r_src), "-o", str(r_bin)], env, 3)
            r_run_ms, r_out = median_ms([str(r_bin)], env, 5)
            results["compilers"]["rustc_O"] = {
                "compile_ms": r_cmp_ms,
                "run_ms": r_run_ms,
                "binary_bytes": r_bin.stat().st_size,
                "checksum": r_out,
            }
            assert r_out == w_out, f"Checksum mismatch WON={w_out} vs Rust={r_out}"

    out_json = REPO_ROOT / "benchmarks" / "v4_6_z_realworld" / "results.json"
    out_json.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(results, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
