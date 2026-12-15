#!/usr/bin/env python3
"""Automatically extract, compile, and run all ```won code blocks in ai/guide/WON-AI-GUIDE-v1.4.md."""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_GUIDE = ROOT / "ai" / "guide" / "WON-AI-GUIDE-v1.4.md"


def extract_won_blocks(md_text: str) -> list[str]:
    return [m.group(1).strip() + "\n" for m in re.finditer(r"```won\s*\n(.*?)```", md_text, re.DOTALL)]


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify all ```won blocks in WON AI Guide")
    ap.add_argument("--wonc", required=True, help="Path to wonc compiler binary")
    ap.add_argument("--guide", default=str(DEFAULT_GUIDE), help="Path to markdown guide")
    args = ap.parse_args()

    guide_path = Path(args.guide)
    blocks = extract_won_blocks(guide_path.read_text(encoding="utf-8"))
    if not blocks:
        print(f"[FAIL] No ```won blocks found in {guide_path}", file=sys.stderr)
        return 1

    with tempfile.TemporaryDirectory(prefix="won_ai_guide_") as td:
        tdir = Path(td)
        for idx, code in enumerate(blocks, start=1):
            src = tdir / f"guide_ex_{idx}.won"
            out_bin = tdir / f"guide_ex_{idx}"
            src.write_text(code, encoding="utf-8")
            rb = subprocess.run(
                [args.wonc, "build", "-o", str(out_bin), str(src)],
                cwd=str(ROOT),
                capture_output=True,
                text=True,
            )
            if rb.returncode != 0:
                print(f"[FAIL] AI Guide block #{idx} failed to compile:\n{rb.stdout}\n{rb.stderr}", file=sys.stderr)
                return 1
            rr = subprocess.run([str(out_bin)], cwd=str(ROOT), capture_output=True, text=True)
            if rr.returncode != 0:
                print(f"[FAIL] AI Guide block #{idx} exited {rr.returncode}:\n{rr.stdout}\n{rr.stderr}", file=sys.stderr)
                return 1
    print(f"[PASS] AI Guide verifier ({guide_path.name}: {len(blocks)}/{len(blocks)} ```won blocks compiled & passed)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
