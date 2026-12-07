#!/usr/bin/env python3
"""Reproducible native compile/cache/runtime baseline harness for WON Phase 2."""

import json
import os
import platform
import shutil
import statistics
import subprocess
import tempfile
import time


def measure_ms(cmd, env=None, runs=5):
    times = []
    for _ in range(runs):
        t0 = time.perf_counter()
        subprocess.run(cmd, env=env, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        times.append((time.perf_counter() - t0) * 1000.0)
    return round(statistics.median(times), 2)


def main():
    root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    poc = os.path.join(root, "compiler", "poc")
    with tempfile.TemporaryDirectory() as tmp:
        wonc = os.path.join(tmp, "wonc")
        subprocess.run(["go", "build", "-o", wonc, "./cmd/wonc"], cwd=poc, check=True)
        ver = subprocess.check_output([wonc, "version"], text=True).strip()

        cache_dir = os.path.join(tmp, "cache")
        env = os.environ.copy()
        env["WON_CACHE_DIR"] = cache_dir

        apps = [
            ("multi_mod_app", os.path.join(root, "examples", "phase2_apps", "multi_mod_app", "main.won")),
            ("zlib_compression", os.path.join(root, "examples", "zlib_compression.won")),
            ("sqlite_app", os.path.join(root, "examples", "phase2_apps", "sqlite_app", "main.won")),
        ]
        results = []
        for name, entry in apps:
            out_bin = os.path.join(tmp, name)
            cold_ms = measure_ms([wonc, "build", "--no-cache", "-o", out_bin, entry], env=env, runs=3)
            # Warm cache once, then measure cache hit
            shutil.rmtree(cache_dir, ignore_errors=True)
            subprocess.run([wonc, "build", "-o", out_bin, entry], env=env, check=True, stdout=subprocess.DEVNULL)
            cached_ms = measure_ms([wonc, "build", "-o", out_bin, entry], env=env, runs=5)
            exec_ms = measure_ms([out_bin], runs=10)
            size_bytes = os.path.getsize(out_bin)
            results.append({
                "app": name,
                "cold_build_ms": cold_ms,
                "cached_build_ms": cached_ms,
                "exec_ms": exec_ms,
                "binary_bytes": size_bytes,
            })

        print(json.dumps({
            "platform": f"{platform.system()} {platform.machine()} {platform.release()}",
            "wonc_version": ver.splitlines(),
            "results": results,
        }, indent=2))


if __name__ == "__main__":
    main()
