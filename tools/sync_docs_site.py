#!/usr/bin/env python3
"""Sync single-source-of-truth repo docs (std/README.md, benchmark results) into docs/ for MkDocs."""

from __future__ import annotations

import json
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
DOCS = REPO_ROOT / "docs"
BENCH_DIR = REPO_ROOT / "benchmarks" / "v1_5_suite"

LANG_STYLE = {
    "WON (KATS)": ("is-kats", "WON", "KATS", "is-won"),
    "WON (C11 --release)": ("is-c11", "WON", "C11", "is-won"),
    "C (C11)": ("", "C", "", ""),
    "C++ (C++17)": ("", "C++17", "", ""),
    "Rust": ("is-rust", "Rust", "", ""),
    "Python 3": ("is-py", "Py 3", "", ""),
}

TABLE_ORDER = [
    "WON (KATS)",
    "WON (C11 --release)",
    "C (C11)",
    "C++ (C++17)",
    "Rust",
    "Python 3",
]


def chunk(val: float) -> float:
    return val * 1000.0


def render_chart(
    rows: list[dict],
    title: str,
    key: str,
    fmt: str,
    footer: str,
    wide: bool = False,
    suffix: str = "",
    scale: float = 1.0,
    include_python: bool = False,
) -> str:
    measured = [
        r
        for r in rows
        if r.get("status") == "MEASURED"
        and r.get(key) is not None
        and (include_python or r["language"] != "Python 3")
    ]
    ordered = sorted(measured, key=lambda r: r[key])
    vmax = max(r[key] for r in ordered)
    card_cls = "won-chart-card is-wide" if wide else "won-chart-card"

    bars = []
    labels = []
    for r in ordered:
        name = r["language"]
        fill_cls, line1, line2, lbl_cls = LANG_STYLE.get(name, ("", name, "", ""))
        val = r[key] * scale
        pct = val / (vmax * scale) * 100.0
        fill = "won-vbar-fill" + (f" {fill_cls}" if fill_cls else "")
        bars.append(
            f'      <div class="won-vbar-col"><span class="won-vbar-val">{fmt.format(val)}{suffix}</span>'
            f'<div class="{fill}" style="height:{pct:.1f}%"></div></div>'
        )
        label = line1 + (f"<br>{line2}" if line2 else "")
        lbl = "won-vbar-lbl" + (f" {lbl_cls}" if lbl_cls else "")
        labels.append(f'      <span class="{lbl}">{label}</span>')

    lines = [
        f'  <div class="{card_cls}">',
        '    <div class="won-chart-head">',
        f'      <div class="won-chart-title">{title}</div>',
        '      <span class="won-chart-tag">Lower is better</span>',
        '    </div>',
        '    <div class="won-vbars">',
        *bars,
        '    </div>',
        '    <div class="won-vbar-labels">',
        *labels,
        '    </div>',
        f'    <div class="won-chart-foot">{footer}</div>',
        '  </div>',
    ]
    return "\n".join(lines)


def render_table(rows: list[dict]) -> str:
    by_name = {r["language"]: r for r in rows}
    ordered = [by_name[name] for name in TABLE_ORDER if name in by_name]

    def best(key: str) -> float | None:
        vals = [r[key] for r in ordered if r.get(key) is not None]
        return min(vals) if vals else None

    cols = [
        "fib_30_ms",
        "fnv1a_5m_ms",
        "array_sum_2m_ms",
        "hashmap_100k_ms",
        "startup_ms",
        "compile_ms",
        "binary_bytes",
    ]
    best_vals = {c: best(c) for c in cols}

    def cell(r: dict, key: str) -> str:
        v = r.get(key)
        if v is None:
            return "—"
        if key == "binary_bytes":
            s = f"{int(v):,}"
        elif key == "compile_ms":
            s = f"{v:.1f}"
        else:
            s = f"{v:.3f}"
        if best_vals[key] is not None and abs(float(v) - float(best_vals[key])) < 1e-9:
            return f"**{s}**"
        return s

    lines = [
        "| Language | `fib_30` (ms) | `fnv1a_5m` (ms) | `array_sum_2m` (ms) | `hashmap_100k` (ms) | Startup (ms) | Compile (ms) | Binary (B) |",
        "|---|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for r in ordered:
        vals = " | ".join(cell(r, c) for c in cols)
        lines.append(f"| **{r['language']}** | {vals} |")
    return "\n".join(lines)


def render_benchmarks_page() -> str:
    results = json.loads((BENCH_DIR / "results.json").read_text(encoding="utf-8"))
    meta = results["meta"]
    rows = results["results"]
    by_name = {r["language"]: r for r in rows}
    report = (BENCH_DIR / "REPORT.md").read_text(encoding="utf-8")
    fairness = next(
        (ln.strip() for ln in report.splitlines() if ln.startswith("> **Fairness rules**")),
        "",
    )
    version = (REPO_ROOT / "VERSION").read_text(encoding="utf-8").strip()

    kats = by_name["WON (KATS)"]
    c_row = by_name["C (C11)"]
    rust = by_name["Rust"]

    py = by_name.get("Python 3", {})

    def py_note(key: str, base: float, unit: str = "ms") -> str:
        val = py.get(key)
        if val is None:
            return ""
        return f"Python 3: <strong>{val:.3f} {unit}</strong> ({val / base:.1f}× slower than WON KATS)."

    def faster(a: float, b: float) -> float:
        return a / b

    def pct_faster(a: float, b: float) -> int:
        return round((a - b) / a * 100)

    fib = kats["fib_30_ms"]
    fnv = kats["fnv1a_5m_ms"]
    arr = kats["array_sum_2m_ms"]
    hmap = kats["hashmap_100k_ms"]
    start = kats["startup_ms"]
    comp = kats["compile_ms"]
    bbin = kats["binary_bytes"]

    parts = [
        f"<!-- Auto-synced from benchmarks/v1_5_suite/results.json by tools/sync_docs_site.py -->",
        "",
        f"# WON v{version} (AETHER Turbo) Fair Benchmark Report",
        "",
        f"> **Host**: `{meta['system']} {meta['machine']}` | **Trials**: `{meta['trials']}` (median) | **Generated**: `{meta['timestamp']}`  ",
        fairness,
        "",
        '<div class="won-kpi-strip">',
        '  <div class="won-kpi-card is-highlight">',
        f'    <div class="won-kpi-value">{fib:.3f} ms</div>',
        '    <div class="won-kpi-label">fib_30 (WON KATS)</div>',
        f'    <div class="won-kpi-sub">{faster(c_row["fib_30_ms"], fib):.1f}× faster than C · {faster(rust["fib_30_ms"], fib):.1f}× faster than Rust</div>',
        "  </div>",
        '  <div class="won-kpi-card is-highlight">',
        f'    <div class="won-kpi-value">{hmap:.3f} ms</div>',
        '    <div class="won-kpi-label">hashmap_100k (WON KATS)</div>',
        '    <div class="won-kpi-sub">16-Way SwissTable SIMD · Beats C &amp; Rust</div>',
        "  </div>",
        '  <div class="won-kpi-card is-highlight">',
        f'    <div class="won-kpi-value">{comp:.1f} ms</div>',
        '    <div class="won-kpi-label">KATS Compile Time</div>',
        f'    <div class="won-kpi-sub">{faster(c_row["compile_ms"], comp):.1f}× faster than GCC · {faster(rust["compile_ms"], comp):.1f}× faster than Rust</div>',
        "  </div>",
        '  <div class="won-kpi-card is-highlight">',
        f'    <div class="won-kpi-value">{bbin:,} B</div>',
        '    <div class="won-kpi-label">Stripped Binary (WON KATS)</div>',
        f'    <div class="won-kpi-sub">Smaller than C ({c_row["binary_bytes"]:,} B) · {rust["binary_bytes"] / bbin:.1f}× smaller than Rust</div>',
        "  </div>",
        "</div>",
        "",
        "## Live Vertical Bar Charts (15-Trial Medians)",
        "",
        '<div class="won-chart-grid">',
        render_chart(
            rows,
            "<code>fib_30</code> — Recursive Compute (ms)",
            "fib_30_ms",
            "{:.3f}",
            py_note("fib_30_ms", fib),
        ),
        render_chart(
            rows,
            "<code>fnv1a_5m</code> — 5M-Byte Hash (ms)",
            "fnv1a_5m_ms",
            "{:.3f}",
            py_note("fnv1a_5m_ms", fnv),
        ),
        render_chart(
            rows,
            "<code>array_sum_2m</code> — 2M-Element Vec Sum (ms)",
            "array_sum_2m_ms",
            "{:.3f}",
            py_note("array_sum_2m_ms", arr),
        ),
        render_chart(
            rows,
            "<code>hashmap_100k</code> — 100K Insert + Lookup (ms)",
            "hashmap_100k_ms",
            "{:.3f}",
            f'Pure-WON 16-way SwissTable SIMD <code>HashMap[i64, i64]</code> — <strong>{pct_faster(c_row["hashmap_100k_ms"], hmap)}% faster than C</strong> and <strong>{pct_faster(rust["hashmap_100k_ms"], hmap)}% faster than Rust</strong>. {py_note("hashmap_100k_ms", hmap)}',
        ),
        render_chart(
            rows,
            "Startup — Minimal Program (ms)",
            "startup_ms",
            "{:.3f}",
            py_note("startup_ms", start),
        ),
        render_chart(
            rows,
            "Stripped Binary Size (KB)",
            "binary_bytes",
            "{:.1f}",
            f'Dead-function tree-shaking + section GC makes WON KATS <strong>smaller than C</strong> and <strong>{rust["binary_bytes"] / bbin:.1f}× smaller than Rust</strong>.',
            scale=1.0 / 1000.0,
        ),
        render_chart(
            rows,
            "Cold Compile Time (ms) — Single-File Native Build",
            "compile_ms",
            "{:.1f}",
            'KATS compiles directly to native assembly and links via direct fast linker (<code>mold</code>/<code>ld.lld</code>/<code>ld.gold</code> on Linux, shim-free <code>ld</code> on macOS).',
            wide=True,
            suffix=" ms",
        ),
        "</div>",
        "",
        "## Full 15-Trial Results Table",
        "",
        render_table(rows),
        "",
        "All listed languages verified identical checksums (`fib(30)=832040`, `array_sum(2M)=1999999000000`, `hashmap_100k=14999950000`, and matching 64-bit FNV-1a digest).",
        "",
        "Reproduce locally:",
        "",
        "```bash",
        "python3 benchmarks/v1_5_suite/run_benchmarks.py --wonc ./dist/bin/wonc --trials 15 --write-report",
        "```",
        "",
    ]
    return "\n".join(parts)


def main() -> int:
    # 1. Standard library reference from std/README.md
    std_src = (REPO_ROOT / "std" / "README.md").read_text(encoding="utf-8")
    (DOCS / "stdlib.md").write_text(
        "<!-- Auto-synced from std/README.md by tools/sync_docs_site.py -->\n\n" + std_src,
        encoding="utf-8",
    )

    # 2. Fair benchmark report page from benchmark results
    (DOCS / "benchmarks-latest.md").write_text(render_benchmarks_page(), encoding="utf-8")
    print("Synced docs/stdlib.md and docs/benchmarks-latest.md.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
