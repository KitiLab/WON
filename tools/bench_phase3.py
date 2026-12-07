#!/usr/bin/env python3
"""ADR-005 compliant Phase 3 performance benchmark runner (5 warmups, 30 runs)."""

from __future__ import annotations

import json
import math
import os
import platform
import statistics
import subprocess
import tempfile
import time
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent.parent
WONC = Path(os.environ.get("WONC_BIN", "/tmp/wonc2"))
CC = os.environ.get("CC", "clang" if platform.system().lower() == "darwin" else "gcc")

C_FIB = """#include <stdio.h>
#include <stdint.h>
int32_t fib(int32_t n) {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}
int main(void) {
    int32_t v = fib(28);
    return (v == 317811) ? 0 : 1;
}
"""

WON_FIB = """fn fib(n: i32) -> i32:
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)

fn main() -> i32:
    let v = fib(28)
    if v == 317811:
        return 0
    return 1
"""

C_LOOP = """#include <stdint.h>
int main(void) {
    int64_t acc = 0;
    for (int64_t i = 1; i <= 5000000; i++) {
        acc += (i * 3);
    }
    return (acc != 0) ? 0 : 1;
}
"""

WON_LOOP = """fn main() -> i32:
    var acc: i64 = 0
    var i: i64 = 1
    while i <= 5000000:
        acc = acc + (i * 3)
        i = i + 1
    if acc != 0:
        return 0
    return 1
"""


def _percentile(sorted_vals: list[float], p: float) -> float:
    k = (len(sorted_vals) - 1) * p
    f = math.floor(k)
    c = math.ceil(k)
    if f == c:
        return sorted_vals[int(k)]
    return sorted_vals[f] * (c - k) + sorted_vals[c] * (k - f)


def measure_bin(bin_path: Path, warmups: int = 5, runs: int = 30) -> dict[str, Any]:
    for _ in range(warmups):
        r = subprocess.run([str(bin_path)], capture_output=True)
        assert r.returncode == 0, f"warmup failed for {bin_path}: rc={r.returncode}"
    samples: list[float] = []
    for _ in range(runs):
        t0 = time.perf_counter()
        r = subprocess.run([str(bin_path)], capture_output=True)
        dt = (time.perf_counter() - t0) * 1000.0  # ms
        assert r.returncode == 0, f"run failed for {bin_path}: rc={r.returncode}"
        samples.append(dt)
    s = sorted(samples)
    q1 = _percentile(s, 0.25)
    q3 = _percentile(s, 0.75)
    return {
        "warmups": warmups,
        "runs": runs,
        "unit": "ms",
        "median_ms": round(statistics.median(s), 4),
        "iqr_ms": round(q3 - q1, 4),
        "p99_ms": round(_percentile(s, 0.99), 4),
        "mean_ms": round(statistics.mean(s), 4),
        "stddev_ms": round(statistics.stdev(s), 4),
        "min_ms": round(s[0], 4),
        "max_ms": round(s[-1], 4),
        "binary_bytes": bin_path.stat().st_size,
    }


def main() -> int:
    assert WONC.exists(), f"missing WONC binary: {WONC}"
    cc_ver = subprocess.run([CC, "--version"], capture_output=True, text=True).stdout.splitlines()[0]
    results: dict[str, Any] = {
        "methodology": "ADR-005 (5 warmups, 30 measured runs, correctness asserted)",
        "host": {
            "system": platform.system(),
            "release": platform.release(),
            "machine": platform.machine(),
            "cpu": subprocess.run(["sysctl", "-n", "machdep.cpu.brand_string"], capture_output=True, text=True).stdout.strip()
            if platform.system().lower() == "darwin"
            else platform.processor(),
            "c_compiler": cc_ver,
            "wonc": str(WONC),
        },
        "workloads": {},
    }

    with tempfile.TemporaryDirectory(prefix="won_bench_") as td:
        tmp = Path(td)
        for wname, c_src, won_src in [
            ("fib_28", C_FIB, WON_FIB),
            ("loop_5m", C_LOOP, WON_LOOP),
        ]:
            c_file = tmp / f"{wname}.c"
            c_bin = tmp / f"{wname}_c"
            w_file = tmp / f"{wname}.won"
            w_bin = tmp / f"{wname}_won"
            c_file.write_text(c_src, encoding="utf-8")
            w_file.write_text(won_src, encoding="utf-8")

            subprocess.run([CC, "-std=c11", "-O3", str(c_file), "-o", str(c_bin)], check=True)
            subprocess.run([str(WONC), "build", "--release", "-o", str(w_bin), str(w_file)], cwd=ROOT, check=True)

            results["workloads"][wname] = {
                "c_O3": measure_bin(c_bin),
                "won_release": measure_bin(w_bin),
            }

    out_json = ROOT / "docs" / "performance" / "phase3-baseline.json"
    out_json.parent.mkdir(parents=True, exist_ok=True)
    out_json.write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(results, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
