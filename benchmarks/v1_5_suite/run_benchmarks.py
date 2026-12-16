#!/usr/bin/env python3
"""WON v3.3.0 multi-language fair benchmark suite (WON C11, WON Native x86_64, C, C++, Rust, Zig, Go, Python)."""

from __future__ import annotations

import argparse
import json
import platform
import shutil
import statistics
import subprocess
import sys
import tempfile
import time
from pathlib import Path

SUITE_DIR = Path(__file__).resolve().parent
REPO_ROOT = SUITE_DIR.parents[1]
SRC_DIR = SUITE_DIR / "src"


def parse_metrics(stdout: str) -> dict[str, int]:
    out: dict[str, int] = {}
    for tok in stdout.strip().split():
        if "=" in tok:
            k, v = tok.split("=", 1)
            out[k] = int(v)
    return out


def measure_cmd(cmd: list[str], cwd: Path, trials: int, warmup: int = 1) -> tuple[list[dict[str, int]], list[float]]:
    for _ in range(warmup):
        r = subprocess.run(cmd, cwd=str(cwd), capture_output=True, text=True)
        if r.returncode != 0:
            raise RuntimeError(f"benchmark failed ({cmd}): {r.stdout}\n{r.stderr}")
    samples: list[dict[str, int]] = []
    wall_ms: list[float] = []
    for _ in range(trials):
        t0 = time.perf_counter()
        r = subprocess.run(cmd, cwd=str(cwd), capture_output=True, text=True)
        t1 = time.perf_counter()
        if r.returncode != 0:
            raise RuntimeError(f"benchmark failed ({cmd}): {r.stdout}\n{r.stderr}")
        m = parse_metrics(r.stdout)
        if m.get("fib") != 832040 or m.get("arr") != 1999999000000 or m.get("map") != 14999950000:
            raise RuntimeError(f"checksum mismatch ({cmd}): {m}")
        samples.append(m)
        wall_ms.append((t1 - t0) * 1000.0)
    return samples, wall_ms


def measure_startup(cmd: list[str], cwd: Path, trials: int) -> float:
    times: list[float] = []
    for _ in range(trials):
        t0 = time.perf_counter()
        r = subprocess.run(cmd, cwd=str(cwd), capture_output=True, text=True)
        t1 = time.perf_counter()
        if r.returncode != 0:
            raise RuntimeError(f"startup probe failed: {cmd}")
        times.append((t1 - t0) * 1000.0)
    return round(statistics.median(times), 3)


def bench_language(
    name: str,
    compiler_cmd: list[str] | None,
    run_cmd: list[str],
    startup_cmd: list[str] | None,
    bin_path: Path | None,
    cwd: Path,
    trials: int,
) -> dict:
    compile_ms: float | None = None
    if compiler_cmd is not None:
        t0 = time.perf_counter()
        rc = subprocess.run(compiler_cmd, cwd=str(cwd), capture_output=True, text=True)
        t1 = time.perf_counter()
        if rc.returncode != 0:
            return {"language": name, "status": "BUILD_FAILED", "error": (rc.stdout + rc.stderr).strip()[:300]}
        compile_ms = round((t1 - t0) * 1000.0, 2)

    bin_bytes = bin_path.stat().st_size if (bin_path and bin_path.exists()) else None
    samples, wall_ms = measure_cmd(run_cmd, cwd=cwd, trials=trials, warmup=1)
    startup_ms = measure_startup(startup_cmd, cwd=cwd, trials=max(3, trials)) if startup_cmd else None

    return {
        "language": name,
        "status": "MEASURED",
        "compile_ms": compile_ms,
        "binary_bytes": bin_bytes,
        "startup_ms": startup_ms,
        "fib_30_ms": round(statistics.median(s["fib_us"] for s in samples) / 1000.0, 3),
        "fnv1a_5m_ms": round(statistics.median(s["fnv_us"] for s in samples) / 1000.0, 3),
        "array_sum_2m_ms": round(statistics.median(s["arr_us"] for s in samples) / 1000.0, 3),
        "hashmap_100k_ms": round(statistics.median(s["map_us"] for s in samples) / 1000.0, 3),
        "wall_total_ms": round(statistics.median(wall_ms), 3),
        "fnv_checksum": samples[0]["fnv"],
    }


def render_markdown(meta: dict, rows: list[dict]) -> str:
    lines = [
        "# WON v3.3.0 Fair Benchmark Report",
        "",
        f"> **Host**: `{meta['system']} {meta['machine']}` | **Trials**: `{meta['trials']}` (median) | **Generated**: `{meta['timestamp']}`",
        "> **Fairness rules**: Equal optimization & symbol-stripping flags across C-toolchain compiled languages (`-O3` + dead-strip/strip for WON C11, C11, C++17; `-C opt-level=3 -C strip=symbols` for Rust; `-OReleaseFast -fstrip` for Zig; `-ldflags=\"-s -w\"` for Go). **WON (Native x86_64)** uses the zero-C-codegen `--backend=native` SSA IR + 17-pass optimizer directly. Pure-WON `Vec[i64]` and `HashMap[i64, i64]` loops (no C-intrinsic shortcuts).",
        "",
        "| Language | Status | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |",
        "|---|---|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for r in rows:
        if r["status"] != "MEASURED":
            lines.append(f"| **{r['language']}** | `{r['status']}` | — | — | — | — | — | — | — |")
        else:
            st = f"{r['startup_ms']:.3f}" if r["startup_ms"] is not None else "—"
            cm = f"{r['compile_ms']:.1f}" if r["compile_ms"] is not None else "—"
            bb = f"{r['binary_bytes']:,}" if r["binary_bytes"] is not None else "—"
            lines.append(
                f"| **{r['language']}** | `MEASURED` | {r['fib_30_ms']:.3f} | {r['fnv1a_5m_ms']:.3f} | {r['array_sum_2m_ms']:.3f} | {r['hashmap_100k_ms']:.3f} | {st} | {cm} | {bb} |"
            )
    lines.append("")
    lines.append("All `MEASURED` languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).")
    return "\n".join(lines) + "\n"


def main() -> int:
    ap = argparse.ArgumentParser(description="Run WON v3.3.0 multi-language fair benchmark suite")
    ap.add_argument("--wonc", required=True, help="Path to wonc compiler binary")
    ap.add_argument("--trials", type=int, default=15, help="Number of measured trials per language")
    ap.add_argument("--quick", action="store_true", help="Quick CI mode (3 trials, skips slow Python 5M loop)")
    ap.add_argument("--write-report", action="store_true", help="Write REPORT.md and results.json into benchmarks/v1_5_suite/")
    args = ap.parse_args()

    trials = 3 if args.quick else args.trials
    wonc_bin = Path(args.wonc).resolve()
    rows: list[dict] = []
    is_macos = platform.system() == "Darwin"
    is_x86_64 = platform.machine().lower() in ("x86_64", "amd64")
    c_strip_flags = ["-Wl,-dead_strip"] if is_macos else ["-ffunction-sections", "-fdata-sections", "-Wl,--gc-sections", "-s"]

    with tempfile.TemporaryDirectory(prefix="won_v33_bench_") as td:
        tdir = Path(td)

        # Tiny startup probe sources
        won_hi = tdir / "hi.won"
        won_hi.write_text("fn main() -> i64:\n    return 0\n", encoding="utf-8")
        c_hi = tdir / "hi.c"
        c_hi.write_text("int main(void){return 0;}\n", encoding="utf-8")
        cpp_hi = tdir / "hi.cpp"
        cpp_hi.write_text("int main(){return 0;}\n", encoding="utf-8")
        rs_hi = tdir / "hi.rs"
        rs_hi.write_text("fn main(){}\n", encoding="utf-8")
        zig_hi = tdir / "hi.zig"
        zig_hi.write_text("pub fn main() void {}\n", encoding="utf-8")
        go_hi = tdir / "hi.go"
        go_hi.write_text("package main\nfunc main(){}\n", encoding="utf-8")

        # 1a. WON (C11 --release)
        won_bin = tdir / "bench_won_c11"
        won_hi_bin = tdir / "hi_won_c11"
        subprocess.run([str(wonc_bin), "build", "--release", "-o", str(won_hi_bin), str(won_hi)], cwd=str(REPO_ROOT), check=True, capture_output=True)
        rows.append(bench_language(
            "WON (C11 --release)",
            [str(wonc_bin), "build", "--release", "-o", str(won_bin), str(SRC_DIR / "bench.won")],
            [str(won_bin)],
            [str(won_hi_bin)],
            won_bin,
            REPO_ROOT,
            trials,
        ))

        # 1b. WON (Native x86_64)
        if is_x86_64:
            won_nat_bin = tdir / "bench_won_native"
            won_nat_hi_bin = tdir / "hi_won_native"
            # Warm cached won_rt_native.o via startup probe build
            subprocess.run([str(wonc_bin), "build", "--backend=native", "-o", str(won_nat_hi_bin), str(won_hi)], cwd=str(REPO_ROOT), check=True, capture_output=True)
            rows.append(bench_language(
                "WON (Native x86_64)",
                [str(wonc_bin), "build", "--backend=native", "-o", str(won_nat_bin), str(SRC_DIR / "bench.won")],
                [str(won_nat_bin)],
                [str(won_nat_hi_bin)],
                won_nat_bin,
                REPO_ROOT,
                trials,
            ))
        else:
            rows.append({"language": "WON (Native x86_64)", "status": "UNSUPPORTED_ARCH"})

        # 2. C (C11)
        cc = shutil.which("cc") or shutil.which("gcc") or shutil.which("clang")
        if cc:
            c_bin = tdir / "bench_c"
            c_hi_bin = tdir / "hi_c"
            subprocess.run([cc, "-std=c11", "-O3", *c_strip_flags, str(c_hi), "-o", str(c_hi_bin)], check=True, capture_output=True)
            rows.append(bench_language(
                "C (C11)",
                [cc, "-std=c11", "-O3", *c_strip_flags, str(SRC_DIR / "bench.c"), "-o", str(c_bin)],
                [str(c_bin)],
                [str(c_hi_bin)],
                c_bin,
                REPO_ROOT,
                trials,
            ))
        else:
            rows.append({"language": "C (C11)", "status": "NOT INSTALLED"})

        # 3. C++ (C++17)
        cxx = shutil.which("c++") or shutil.which("g++") or shutil.which("clang++")
        if cxx:
            cpp_bin = tdir / "bench_cpp"
            cpp_hi_bin = tdir / "hi_cpp"
            subprocess.run([cxx, "-std=c++17", "-O3", *c_strip_flags, str(cpp_hi), "-o", str(cpp_hi_bin)], check=True, capture_output=True)
            rows.append(bench_language(
                "C++ (C++17)",
                [cxx, "-std=c++17", "-O3", *c_strip_flags, str(SRC_DIR / "bench.cpp"), "-o", str(cpp_bin)],
                [str(cpp_bin)],
                [str(cpp_hi_bin)],
                cpp_bin,
                REPO_ROOT,
                trials,
            ))
        else:
            rows.append({"language": "C++ (C++17)", "status": "NOT INSTALLED"})

        # 4. Rust
        rustc = shutil.which("rustc")
        if rustc:
            rs_bin = tdir / "bench_rs"
            rs_hi_bin = tdir / "hi_rs"
            subprocess.run([rustc, "-C", "opt-level=3", "-C", "strip=symbols", str(rs_hi), "-o", str(rs_hi_bin)], check=True, capture_output=True)
            rows.append(bench_language(
                "Rust",
                [rustc, "-C", "opt-level=3", "-C", "strip=symbols", str(SRC_DIR / "bench.rs"), "-o", str(rs_bin)],
                [str(rs_bin)],
                [str(rs_hi_bin)],
                rs_bin,
                REPO_ROOT,
                trials,
            ))
        else:
            rows.append({"language": "Rust", "status": "NOT INSTALLED"})

        # 5. Zig
        zig = shutil.which("zig")
        if zig:
            zig_bin = tdir / "bench_zig"
            zig_hi_bin = tdir / "hi_zig"
            subprocess.run([zig, "build-exe", "-OReleaseFast", "-fstrip", f"-femit-bin={zig_hi_bin}", str(zig_hi)], check=True, capture_output=True)
            rows.append(bench_language(
                "Zig",
                [zig, "build-exe", "-OReleaseFast", "-fstrip", "-lc", f"-femit-bin={zig_bin}", str(SRC_DIR / "bench.zig")],
                [str(zig_bin)],
                [str(zig_hi_bin)],
                zig_bin,
                REPO_ROOT,
                trials,
            ))
        else:
            rows.append({"language": "Zig", "status": "NOT INSTALLED"})

        # 6. Go
        go_bin_tool = shutil.which("go")
        if go_bin_tool:
            go_out = tdir / "bench_go"
            go_hi_bin = tdir / "hi_go"
            subprocess.run([go_bin_tool, "build", "-ldflags=-s -w", "-o", str(go_hi_bin), str(go_hi)], check=True, capture_output=True)
            rows.append(bench_language(
                "Go",
                [go_bin_tool, "build", "-ldflags=-s -w", "-o", str(go_out), str(SRC_DIR / "bench.go")],
                [str(go_out)],
                [str(go_hi_bin)],
                go_out,
                REPO_ROOT,
                trials,
            ))
        else:
            rows.append({"language": "Go", "status": "NOT INSTALLED"})

        # 7. Python 3
        py3 = shutil.which("python3")
        if py3 and not args.quick:
            rows.append(bench_language(
                "Python 3",
                None,
                [py3, str(SRC_DIR / "bench.py")],
                [py3, "-c", "pass"],
                None,
                REPO_ROOT,
                min(3, trials),
            ))
        elif py3:
            rows.append({"language": "Python 3", "status": "SKIPPED_QUICK"})
        else:
            rows.append({"language": "Python 3", "status": "NOT INSTALLED"})

    # Verify all measured FNV checksums match WON
    measured = [r for r in rows if r["status"] == "MEASURED"]
    assert measured and measured[0]["language"].startswith("WON"), f"WON benchmark failed: {rows[0]}"
    ref_fnv = measured[0]["fnv_checksum"]
    for r in measured:
        assert r["fnv_checksum"] == ref_fnv, f"FNV mismatch for {r['language']}: {r['fnv_checksum']} != {ref_fnv}"

    meta = {
        "system": platform.system(),
        "machine": platform.machine(),
        "trials": trials,
        "timestamp": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
    }
    md = render_markdown(meta, rows)
    if args.write_report:
        (SUITE_DIR / "REPORT.md").write_text(md, encoding="utf-8")
        (SUITE_DIR / "results.json").write_text(json.dumps({"meta": meta, "results": rows}, indent=2) + "\n", encoding="utf-8")
    print(md)
    return 0


if __name__ == "__main__":
    sys.exit(main())
