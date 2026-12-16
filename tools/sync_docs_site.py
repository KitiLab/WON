#!/usr/bin/env python3
"""Sync single-source-of-truth repo docs (std/README.md, benchmarks/v1_5_suite/REPORT.md) into docs/ for MkDocs."""

from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
DOCS = REPO_ROOT / "docs"


def main() -> int:
    # 1. Standard library reference from std/README.md
    std_src = (REPO_ROOT / "std" / "README.md").read_text(encoding="utf-8")
    (DOCS / "stdlib.md").write_text(
        "<!-- Auto-synced from std/README.md by tools/sync_docs_site.py -->\n\n" + std_src,
        encoding="utf-8",
    )

    # 2. Fair benchmark report from benchmarks/v1_5_suite/REPORT.md
    bench_src = (REPO_ROOT / "benchmarks" / "v1_5_suite" / "REPORT.md").read_text(encoding="utf-8")
    bench_page = (
        "<!-- Auto-synced from benchmarks/v1_5_suite/REPORT.md by tools/sync_docs_site.py -->\n\n"
        + bench_src
        + "\n## Visual Comparison\n\n"
        + "![WON v3.3.0 Fair Benchmarks](assets/won-benchmarks.svg)\n\n"
        + "## Native `x86_64` Backend Optimization Progression\n\n"
        + "For pass-by-pass native backend benchmarks (`Passes 1–15`, `4.17×` wall-time speedup and `~4.6–5×` faster builds vs. C11) and Stage 2 == Stage 3 native self-hosting hashes, see the [Native `x86_64` Backend](native-backend.md) guide.\n\n"
        + "## Multi-Core HPC Suite\n\n"
        + "Run the fair multi-core HPC comparison (`--native` + `std::sync::par` vs equal-thread C11 `-O3 -march=native -pthread` and 1-thread C11) locally:\n\n"
        + "```bash\n"
        + "python3 benchmarks/v2_1_hpc/run_hpc_bench.py --wonc ./dist/bin/wonc --trials 15\n"
        + "```\n"
    )
    (DOCS / "benchmarks-latest.md").write_text(bench_page, encoding="utf-8")
    print("Synced docs/stdlib.md and docs/benchmarks-latest.md.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
