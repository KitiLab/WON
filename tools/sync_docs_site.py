#!/usr/bin/env python3
"""Sync single-source-of-truth repo docs (std/README.md) into docs/ for MkDocs without clobbering designed pages."""

from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
DOCS = REPO_ROOT / "docs"


def main() -> int:
    std_src = (REPO_ROOT / "std" / "README.md").read_text(encoding="utf-8")
    (DOCS / "stdlib.md").write_text(
        "<!-- Auto-synced from std/README.md by tools/sync_docs_site.py -->\n\n" + std_src,
        encoding="utf-8",
    )
    print("Synced docs/stdlib.md from std/README.md (preserved designed docs/benchmarks-latest.md).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
