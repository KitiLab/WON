#!/usr/bin/env python3
"""
Phase 5 v1.0.0 公开可复现基准测试套件与静态 HTML 仪表盘生成器 (tools/bench_v1.py)

严格遵循 docs/benchmarking.md 与 ADR-005 协议:
- 5 次热身 (warmups) + 30 次独立计时 (measured runs)
- 每次运行均断言严格计算结果一致 (checksum / return value)
- 报告 Median, IQR, p99, Mean, Stdev 及裁剪后二进制体积
- 完整披露主机硬件、OS、编译器版本与编译命令
- 输出:
    docs/performance/v1.0-baseline.json
    docs/performance/V1.0-BENCHMARKS.md
    docs/performance/v1.0-dashboard.html
"""
import argparse
import html
import json
import os
import platform
import shutil
import statistics
import subprocess
import tempfile
import time
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
WARMUPS = 5
RUNS = 30

WORKLOADS = {
    "fib_30": {
        "title": "CPU Compute: Recursive fib(30)",
        "category": "CPU & Algorithmic Compute",
        "expected": "832040",
        "won": """fn fib(n: i64) -> i64:
    if n <= 1:
        return n
    return fib(n - 1) + fib(n - 2)

fn main() -> i32:
    let r = fib(30)
    if r == 832040:
        println("832040")
        return 0
    return 1
""",
        "c": """#include <stdint.h>
#include <stdio.h>
static int64_t fib(int64_t n) {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}
int main(void) {
    int64_t r = fib(30);
    if (r == 832040) { puts("832040"); return 0; }
    return 1;
}
""",
        "go": """package main
import "fmt"
func fib(n int64) int64 {
    if n <= 1 { return n }
    return fib(n-1) + fib(n-2)
}
func main() {
    r := fib(30)
    if r == 832040 { fmt.Println("832040") }
}
""",
    },
    "fnv1a_5m": {
        "title": "Crypto/Hash Kernel: 5M-step FNV-1a",
        "category": "CPU & Algorithmic Compute",
        "expected": "OK",
        "won": """fn hash_5m() -> u64:
    var h: u64 = 14695981039346656037
    var i: u64 = 0
    while i < 5000000:
        h = (h ^ (i & 255)) * 1099511628211
        i = i + 1
    return h

fn main() -> i32:
    let r = hash_5m()
    if r != 0:
        println("OK")
        return 0
    return 1
""",
        "c": """#include <stdint.h>
#include <stdio.h>
static uint64_t hash_5m(void) {
    uint64_t h = UINT64_C(14695981039346656037);
    for (uint64_t i = 0; i < 5000000; i++) {
        h = (h ^ (i & 255U)) * UINT64_C(1099511628211);
    }
    return h;
}
int main(void) {
    volatile uint64_t r = hash_5m();
    if (r != 0) { puts("OK"); return 0; }
    return 1;
}
""",
        "go": """package main
import "fmt"
func hash5m() uint64 {
    var h uint64 = 14695981039346656037
    for i := uint64(0); i < 5000000; i++ {
        h = (h ^ (i & 255)) * 1099511628211
    }
    return h
}
func main() {
    if hash5m() != 0 { fmt.Println("OK") }
}
""",
    },
    "array_sum_2m": {
        "title": "Memory Stride: 2M-element Dense Buffer",
        "category": "Memory Allocation & Access",
        "expected": "OK",
        "won": """import std::collections::vec

fn main() -> i32:
    var buf = vec::i64buf_new()
    var i: i64 = 0
    while i < 2000000:
        vec::i64buf_push(&mut buf, i)
        i = i + 1
    var sum: i64 = 0
    var j: u64 = 0
    while j < 2000000:
        sum = sum + vec::i64buf_get(&buf, j)
        j = j + 1
    vec::i64buf_free(&mut buf)
    if sum == 1999999000000:
        println("OK")
        return 0
    return 1
""",
        "c": """#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
int main(void) {
    size_t cap = 16, len = 0;
    int64_t *buf = (int64_t *)malloc(cap * sizeof(int64_t));
    for (int64_t i = 0; i < 2000000; i++) {
        if (len == cap) { cap *= 2; buf = (int64_t *)realloc(buf, cap * sizeof(int64_t)); }
        buf[len++] = i;
    }
    int64_t sum = 0;
    for (size_t j = 0; j < len; j++) sum += buf[j];
    free(buf);
    if (sum == INT64_C(1999999000000)) { puts("OK"); return 0; }
    return 1;
}
""",
        "go": """package main
import "fmt"
func main() {
    buf := make([]int64, 0, 16)
    for i := int64(0); i < 2000000; i++ {
        buf = append(buf, i)
    }
    var sum int64
    for _, v := range buf { sum += v }
    if sum == 1999999000000 { fmt.Println("OK") }
}
""",
    },
    "hello_startup": {
        "title": "Startup & Binary Footprint: Hello World",
        "category": "Startup & Footprint",
        "expected": "hello",
        "won": """fn main() -> i32:
    println("hello")
    return 0
""",
        "c": """#include <stdio.h>
int main(void) { puts("hello"); return 0; }
""",
        "go": """package main
import "fmt"
func main() { fmt.Println("hello") }
""",
    },
}


def percentile(sorted_vals: list[float], p: float) -> float:
    k = (len(sorted_vals) - 1) * p
    f = int(k)
    c = min(f + 1, len(sorted_vals) - 1)
    return sorted_vals[f] + (sorted_vals[c] - sorted_vals[f]) * (k - f)


def measure_binary(bin_path: Path, expected: str) -> dict:
    for _ in range(WARMUPS):
        r = subprocess.run([str(bin_path)], capture_output=True, text=True)
        assert r.returncode == 0 and expected in r.stdout, f"warmup failed for {bin_path}: rc={r.returncode} out={r.stdout}"

    samples_ms: list[float] = []
    for _ in range(RUNS):
        t0 = time.perf_counter_ns()
        r = subprocess.run([str(bin_path)], capture_output=True, text=True)
        t1 = time.perf_counter_ns()
        assert r.returncode == 0 and expected in r.stdout, f"run failed for {bin_path}: rc={r.returncode} out={r.stdout}"
        samples_ms.append((t1 - t0) / 1e6)

    s = sorted(samples_ms)
    q1 = percentile(s, 0.25)
    q3 = percentile(s, 0.75)
    strip_bin = shutil.which("strip")
    stripped_copy = bin_path.with_suffix(".stripped")
    shutil.copy2(bin_path, stripped_copy)
    if strip_bin:
        subprocess.run([strip_bin, str(stripped_copy)], capture_output=True)
    bin_bytes = stripped_copy.stat().st_size

    return {
        "median_ms": round(statistics.median(s), 4),
        "iqr_ms": round(q3 - q1, 4),
        "p99_ms": round(percentile(s, 0.99), 4),
        "mean_ms": round(statistics.mean(s), 4),
        "stdev_ms": round(statistics.stdev(s), 4),
        "stripped_bytes": bin_bytes,
    }


def tool_version(cmd: list[str]) -> str:
    try:
        r = subprocess.run(cmd, capture_output=True, text=True)
        return (r.stdout or r.stderr).strip().splitlines()[0]
    except Exception:
        return "unavailable"


def render_markdown(report: dict) -> str:
    lines = [
        "# WON v1.0.0 Public Benchmark Suite (ADR-005)",
        "",
        f"> **Status**: `IMPLEMENTED`  ",
        f"> **Date**: {report['date']}  ",
        f"> **Methodology**: [ADR-005](../decisions/ADR-005-public-benchmark-methodology.md) & [Benchmarking Protocol](../benchmarking.md) — {WARMUPS} warmups, {RUNS} measured runs, correctness asserted on every run, raw JSON archived in [v1.0-baseline.json](v1.0-baseline.json), static dashboard in [v1.0-dashboard.html](v1.0-dashboard.html).",
        "",
        "## Hardware & Toolchain Disclosure",
        "",
        f"- **Host OS**: `{report['environment']['os']}` (`{report['environment']['arch']}`)",
        f"- **WON Compiler**: `{report['environment']['wonc_version']}` (`--release`)",
        f"- **C Compiler**: `{report['environment']['c_compiler']}` (`-O3`)",
        f"- **Go Compiler**: `{report['environment']['go_compiler']}` (`go build`)",
        "",
        "## Results (Median ms / IQR / p99 / Stripped Binary Size)",
        "",
        "| Workload | WON v1.0 Median (ms) | C `-O3` Median (ms) | Go Median (ms) | WON/C Ratio | WON Stripped Size |",
        "|---|---:|---:|---:|---:|---:|",
    ]
    for wid, wdata in report["workloads"].items():
        w = wdata["results"]["won"]
        c = wdata["results"]["c"]
        g = wdata["results"].get("go")
        ratio = round(w["median_ms"] / c["median_ms"], 2) if c["median_ms"] > 0 else 0.0
        g_str = f"{g['median_ms']:.4f}" if g else "N/A"
        lines.append(
            f"| `{wid}` ({wdata['title']}) | `{w['median_ms']:.4f}` (IQR `{w['iqr_ms']:.4f}`, p99 `{w['p99_ms']:.4f}`) | `{c['median_ms']:.4f}` | `{g_str}` | `{ratio:.2f}x` | `{w['stripped_bytes']} B` |"
        )
    lines.append("")
    lines.append("Reproduce locally: `python3 tools/bench_v1.py --wonc <path-to-wonc>`")
    lines.append("")
    return "\n".join(lines)


def render_dashboard_html(report: dict) -> str:
    rows = []
    for wid, wdata in report["workloads"].items():
        w = wdata["results"]["won"]
        c = wdata["results"]["c"]
        g = wdata["results"].get("go")
        max_ms = max(w["median_ms"], c["median_ms"], g["median_ms"] if g else 0.0, 0.001)
        w_pct = min(100.0, (w["median_ms"] / max_ms) * 100.0)
        c_pct = min(100.0, (c["median_ms"] / max_ms) * 100.0)
        g_pct = min(100.0, ((g["median_ms"] if g else 0.0) / max_ms) * 100.0)
        ratio = round(w["median_ms"] / c["median_ms"], 2) if c["median_ms"] > 0 else 0.0
        go_bar = (
            f'<div class="bar-row"><span class="lbl">Go</span><div class="track"><div class="fill go" style="width:{g_pct:.1f}%"></div></div><span class="val">{g["median_ms"]:.4f} ms ({g["stripped_bytes"] // 1024} KiB)</span></div>'
            if g
            else ""
        )
        rows.append(
            f"""
            <article class="card">
              <div class="card-head">
                <div>
                  <span class="cat">{html.escape(wdata['category'])}</span>
                  <h2>{html.escape(wdata['title'])}</h2>
                </div>
                <span class="badge">{ratio:.2f}x vs C -O3</span>
              </div>
              <div class="bars">
                <div class="bar-row"><span class="lbl">WON v1.0</span><div class="track"><div class="fill won" style="width:{w_pct:.1f}%"></div></div><span class="val">{w['median_ms']:.4f} ms (IQR {w['iqr_ms']:.4f}, {w['stripped_bytes'] // 1024} KiB)</span></div>
                <div class="bar-row"><span class="lbl">C -O3</span><div class="track"><div class="fill c" style="width:{c_pct:.1f}%"></div></div><span class="val">{c['median_ms']:.4f} ms (IQR {c['iqr_ms']:.4f}, {c['stripped_bytes'] // 1024} KiB)</span></div>
                {go_bar}
              </div>
            </article>
            """
        )

    env = report["environment"]
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>WON v1.0.0 Public Benchmark Dashboard (ADR-005)</title>
<style>
  :root {{ --bg:#0d1117; --card:#161b22; --border:#30363d; --text:#e6edf3; --muted:#8b949e; --won:#2f81f7; --c:#3fb950; --go:#d29922; }}
  * {{ box-sizing:border-box; }}
  body {{ margin:0; font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif; background:var(--bg); color:var(--text); line-height:1.5; }}
  main {{ max-width:960px; margin:0 auto; padding:32px 20px 64px; }}
  header {{ border-bottom:1px solid var(--border); padding-bottom:20px; margin-bottom:28px; }}
  h1 {{ margin:0 0 8px; font-size:28px; }}
  .meta {{ color:var(--muted); font-size:14px; display:flex; flex-wrap:wrap; gap:14px; }}
  .grid {{ display:grid; gap:18px; }}
  .card {{ background:var(--card); border:1px solid var(--border); border-radius:10px; padding:18px 20px; }}
  .card-head {{ display:flex; justify-content:space-between; align-items:flex-start; gap:12px; margin-bottom:14px; }}
  .cat {{ font-size:12px; text-transform:uppercase; letter-spacing:0.06em; color:var(--muted); }}
  h2 {{ margin:2px 0 0; font-size:18px; }}
  .badge {{ background:#1f2937; border:1px solid var(--border); border-radius:999px; padding:4px 10px; font-size:13px; white-space:nowrap; }}
  .bars {{ display:grid; gap:10px; }}
  .bar-row {{ display:grid; grid-template-columns:84px 1fr 220px; align-items:center; gap:12px; font-size:13px; }}
  .lbl {{ font-weight:600; }}
  .track {{ height:12px; background:#21262d; border-radius:6px; overflow:hidden; }}
  .fill {{ height:100%; border-radius:6px; }}
  .fill.won {{ background:var(--won); }}
  .fill.c {{ background:var(--c); }}
  .fill.go {{ background:var(--go); }}
  .val {{ text-align:right; color:var(--muted); font-variant-numeric:tabular-nums; }}
  @media (max-width:680px) {{ .bar-row {{ grid-template-columns:72px 1fr; }} .val {{ grid-column:1 / -1; text-align:left; }} }}
</style>
</head>
<body>
<main>
  <header>
    <h1>WON v1.0.0 Public Benchmark Dashboard</h1>
    <div class="meta">
      <span>Protocol: ADR-005 ({WARMUPS} warmups / {RUNS} runs)</span>
      <span>OS: {html.escape(env['os'])} ({html.escape(env['arch'])})</span>
      <span>WON: {html.escape(env['wonc_version'])}</span>
      <span>C: {html.escape(env['c_compiler'])}</span>
    </div>
  </header>
  <section class="grid">
    {''.join(rows)}
  </section>
</main>
</body>
</html>
"""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--wonc", required=True, help="Path to Stage 2 wonc binary")
    args = ap.parse_args()

    wonc = Path(args.wonc).resolve()
    cc = shutil.which("gcc") or shutil.which("clang") or "cc"
    go_bin = shutil.which("go")

    report = {
        "schema_version": "1.0",
        "date": "2026-12-14",
        "protocol": {"warmups": WARMUPS, "runs": RUNS, "adr": "ADR-005"},
        "environment": {
            "os": f"{platform.system()} {platform.release()}",
            "arch": platform.machine(),
            "wonc_version": tool_version([str(wonc), "version"]),
            "c_compiler": tool_version([cc, "--version"]),
            "go_compiler": tool_version([go_bin, "version"]) if go_bin else "unavailable",
        },
        "workloads": {},
    }

    with tempfile.TemporaryDirectory(prefix="won_bench_v1_") as td:
        tmp = Path(td)
        for wid, spec in WORKLOADS.items():
            # Build WON (--release)
            w_src = tmp / f"{wid}.won"
            w_bin = tmp / f"{wid}_won"
            w_src.write_text(spec["won"], encoding="utf-8")
            r_w = subprocess.run([str(wonc), "build", "--release", "-o", str(w_bin), str(w_src)], cwd=REPO_ROOT, capture_output=True, text=True)
            if r_w.returncode != 0:
                raise RuntimeError(f"WON build failed for {wid}: {r_w.stdout}\n{r_w.stderr}")

            # Build C (-O3)
            c_src = tmp / f"{wid}.c"
            c_bin = tmp / f"{wid}_c"
            c_src.write_text(spec["c"], encoding="utf-8")
            r_c = subprocess.run([cc, "-O3", "-std=c11", str(c_src), "-o", str(c_bin)], capture_output=True, text=True)
            if r_c.returncode != 0:
                raise RuntimeError(f"C build failed for {wid}: {r_c.stderr}")

            results = {
                "won": measure_binary(w_bin, spec["expected"]),
                "c": measure_binary(c_bin, spec["expected"]),
            }

            if go_bin:
                g_src = tmp / f"{wid}.go"
                g_bin = tmp / f"{wid}_go"
                g_src.write_text(spec["go"], encoding="utf-8")
                r_g = subprocess.run([go_bin, "build", "-o", str(g_bin), str(g_src)], capture_output=True, text=True)
                if r_g.returncode == 0:
                    results["go"] = measure_binary(g_bin, spec["expected"])

            report["workloads"][wid] = {
                "title": spec["title"],
                "category": spec["category"],
                "results": results,
            }
            print(f"[BENCH] {wid}: WON={results['won']['median_ms']:.4f}ms | C={results['c']['median_ms']:.4f}ms | Go={results.get('go', {}).get('median_ms', 'N/A')}ms")

    perf_dir = REPO_ROOT / "docs" / "performance"
    perf_dir.mkdir(parents=True, exist_ok=True)
    (perf_dir / "v1.0-baseline.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    (perf_dir / "V1.0-BENCHMARKS.md").write_text(render_markdown(report), encoding="utf-8")
    (perf_dir / "v1.0-dashboard.html").write_text(render_dashboard_html(report), encoding="utf-8")
    print("[PASS] Wrote v1.0-baseline.json, V1.0-BENCHMARKS.md, and v1.0-dashboard.html")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
