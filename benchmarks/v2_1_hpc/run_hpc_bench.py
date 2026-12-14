#!/usr/bin/env python3
"""WON v2.1 HPC 基准测试：WON (--native + SIMD + 多核 std::sync::par) 对比单线程 C11 (-O3)。"""

from __future__ import annotations

import argparse
import platform
import shutil
import statistics
import subprocess
import sys
import tempfile
from pathlib import Path

HPC_DIR = Path(__file__).resolve().parent
REPO_ROOT = HPC_DIR.parents[1]


def parse_kv(s: str) -> dict[str, int]:
    out: dict[str, int] = {}
    for tok in s.strip().split():
        if "=" in tok:
            k, v = tok.split("=", 1)
            out[k] = int(v)
    return out


def run_trials(cmd: list[str], trials: int) -> list[dict[str, int]]:
    # 1 warmup
    r = subprocess.run(cmd, cwd=str(REPO_ROOT), capture_output=True, text=True, check=True)
    _ = parse_kv(r.stdout)
    res: list[dict[str, int]] = []
    for _ in range(trials):
        r = subprocess.run(cmd, cwd=str(REPO_ROOT), capture_output=True, text=True, check=True)
        res.append(parse_kv(r.stdout))
    return res


def main() -> int:
    ap = argparse.ArgumentParser(description="Run WON v2.1 HPC (SIMD + Multi-Core) vs C11 -O3 benchmark")
    ap.add_argument("--wonc", required=True, help="Path to wonc compiler binary")
    ap.add_argument("--trials", type=int, default=15, help="Number of measured trials")
    args = ap.parse_args()

    wonc = str(Path(args.wonc).resolve())
    cc = shutil.which("cc") or shutil.which("gcc") or shutil.which("clang")
    if not cc:
        raise RuntimeError("No C compiler found")

    with tempfile.TemporaryDirectory(prefix="won_v21_hpc_") as td:
        tdir = Path(td)
        won_bin = tdir / "hpc_won"
        c_bin = tdir / "hpc_c"

        subprocess.run([wonc, "build", "--native", "-o", str(won_bin), str(HPC_DIR / "hpc.won")], cwd=str(REPO_ROOT), check=True, capture_output=True)
        subprocess.run([cc, "-std=c11", "-O3", str(HPC_DIR / "hpc.c"), "-o", str(c_bin)], cwd=str(REPO_ROOT), check=True, capture_output=True)

        w_samples = run_trials([str(won_bin)], args.trials)
        threads = w_samples[0]["threads"]
        c_samples = run_trials([str(c_bin), str(threads)], args.trials)

        # Verify bit-identical checksums across all 3 workloads
        assert w_samples[0]["sum"] == c_samples[0]["sum"], "sum mismatch!"
        assert w_samples[0]["dot"] == c_samples[0]["dot"], "dot mismatch!"
        assert w_samples[0]["hash"] == c_samples[0]["hash"], "hash mismatch!"

        def med_ms(samples: list[dict[str, int]], key: str) -> float:
            return round(statistics.median(s[key] for s in samples) / 1000.0, 3)

        w_sum, c_sum = med_ms(w_samples, "sum_us"), med_ms(c_samples, "sum_us")
        w_dot, c_dot = med_ms(w_samples, "dot_us"), med_ms(c_samples, "dot_us")
        w_hash, c_hash = med_ms(w_samples, "hash_us"), med_ms(c_samples, "hash_us")

        print(f"# WON v2.1 HPC Benchmark ({platform.system()} {platform.machine()}, {args.trials} trials median)")
        print(f"WON (`--native` + SIMD + `std::sync::par` on {threads} threads) vs. Idiomatic Single-Threaded C11 (`-O3`)")
        print()
        print("| Workload | WON (`--native`, SIMD + Par) | C11 (`-O3`, 1 thread) | WON Speedup |")
        print("|---|---:|---:|---:|")
        print(f"| **20M `i64` Sum** | **{w_sum:.3f} ms** | {c_sum:.3f} ms | **{c_sum / max(w_sum, 0.001):.2f}x** |")
        print(f"| **20M `i64` Dot Product** | **{w_dot:.3f} ms** | {c_dot:.3f} ms | **{c_dot / max(w_dot, 0.001):.2f}x** |")
        print(f"| **80M Chunked FNV-1a Hash** | **{w_hash:.3f} ms** | {c_hash:.3f} ms | **{c_hash / max(w_hash, 0.001):.2f}x** |")
        print()
        print(f"All checksums verified bit-identical (`sum={w_samples[0]['sum']}`, `dot={w_samples[0]['dot']}`, `hash={w_samples[0]['hash']}`).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
