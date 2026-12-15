#!/usr/bin/env python3
"""WON v2.6 HPC 公平基准测试：WON (--native + SIMD + 多核 std::sync::par) 对比同线程数 C11 (-O3 -march=native -pthread) 与单线程 C11 (-O3 -march=native)。"""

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
    r = subprocess.run(cmd, cwd=str(REPO_ROOT), capture_output=True, text=True, check=True)
    _ = parse_kv(r.stdout)
    res: list[dict[str, int]] = []
    for _ in range(trials):
        r = subprocess.run(cmd, cwd=str(REPO_ROOT), capture_output=True, text=True, check=True)
        res.append(parse_kv(r.stdout))
    return res


def main() -> int:
    ap = argparse.ArgumentParser(description="Run WON v2.6 HPC (SIMD + Multi-Core) vs equal-thread & single-thread C11 (-O3 -march=native)")
    ap.add_argument("--wonc", required=True, help="Path to wonc compiler binary")
    ap.add_argument("--trials", type=int, default=15, help="Number of measured trials")
    args = ap.parse_args()

    wonc = str(Path(args.wonc).resolve())
    cc = shutil.which("cc") or shutil.which("gcc") or shutil.which("clang")
    if not cc:
        raise RuntimeError("No C compiler found")

    with tempfile.TemporaryDirectory(prefix="won_v26_hpc_") as td:
        tdir = Path(td)
        won_bin = tdir / "hpc_won"
        c_bin = tdir / "hpc_c"

        subprocess.run([wonc, "build", "--native", "-o", str(won_bin), str(HPC_DIR / "hpc.won")], cwd=str(REPO_ROOT), check=True, capture_output=True)
        subprocess.run([cc, "-std=c11", "-O3", "-march=native", "-pthread", str(HPC_DIR / "hpc.c"), "-o", str(c_bin)], cwd=str(REPO_ROOT), check=True, capture_output=True)

        w_samples = run_trials([str(won_bin)], args.trials)
        threads = w_samples[0]["threads"]
        c_mt_samples = run_trials([str(c_bin), str(threads), str(threads)], args.trials)
        c_st_samples = run_trials([str(c_bin), str(threads), "1"], args.trials)

        # Verify bit-identical checksums across all 3 runs
        for label, s in (("C11-MT", c_mt_samples[0]), ("C11-1T", c_st_samples[0])):
            assert w_samples[0]["sum"] == s["sum"], f"sum mismatch ({label})!"
            assert w_samples[0]["dot"] == s["dot"], f"dot mismatch ({label})!"
            assert w_samples[0]["hash"] == s["hash"], f"hash mismatch ({label})!"

        def med_ms(samples: list[dict[str, int]], key: str) -> float:
            return round(statistics.median(s[key] for s in samples) / 1000.0, 3)

        w_sum, cmt_sum, cst_sum = med_ms(w_samples, "sum_us"), med_ms(c_mt_samples, "sum_us"), med_ms(c_st_samples, "sum_us")
        w_dot, cmt_dot, cst_dot = med_ms(w_samples, "dot_us"), med_ms(c_mt_samples, "dot_us"), med_ms(c_st_samples, "dot_us")
        w_hash, cmt_hash, cst_hash = med_ms(w_samples, "hash_us"), med_ms(c_mt_samples, "hash_us"), med_ms(c_st_samples, "hash_us")

        print(f"# WON v2.6 Fair HPC Benchmark ({platform.system()} {platform.machine()}, {args.trials} trials median)")
        print(f"WON (`--native` + `std::sync::par`, {threads} threads) vs. C11 (`-O3 -march=native -pthread`, {threads} threads) vs. C11 (`-O3 -march=native`, 1 thread)")
        print()
        print(f"| Workload | WON (`--native`, {threads}T) | C11 (`-O3 -march=native`, {threads}T) | Parity vs C11-{threads}T | C11 (`-O3 -march=native`, 1T) | Speedup vs 1T |")
        print("|---|---:|---:|---:|---:|---:|")
        print(f"| **20M `i64` Sum** | **{w_sum:.3f} ms** | {cmt_sum:.3f} ms | {cmt_sum / max(w_sum, 0.001):.2f}x | {cst_sum:.3f} ms | {cst_sum / max(w_sum, 0.001):.2f}x |")
        print(f"| **20M `i64` Dot Product** | **{w_dot:.3f} ms** | {cmt_dot:.3f} ms | {cmt_dot / max(w_dot, 0.001):.2f}x | {cst_dot:.3f} ms | {cst_dot / max(w_dot, 0.001):.2f}x |")
        print(f"| **80M Chunked FNV-1a Hash** | **{w_hash:.3f} ms** | {cmt_hash:.3f} ms | {cmt_hash / max(w_hash, 0.001):.2f}x | {cst_hash:.3f} ms | {cst_hash / max(w_hash, 0.001):.2f}x |")
        print()
        print(f"All checksums verified bit-identical (`sum={w_samples[0]['sum']}`, `dot={w_samples[0]['dot']}`, `hash={w_samples[0]['hash']}`).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
