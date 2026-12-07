"""Canonical idempotent 4-space WON source formatter (`won fmt`)."""

from __future__ import annotations

from pathlib import Path


def format_won_source(src: str) -> str:
    """Normalizes line endings, tabs -> 4 spaces, trailing whitespace, and final LF."""
    normalized = src.replace("\r\n", "\n").replace("\r", "\n")
    out_lines: list[str] = []
    blank_run = 0
    for line in normalized.split("\n"):
        stripped_right = line.rstrip(" \t")
        if stripped_right == "":
            blank_run += 1
            if blank_run <= 2:
                out_lines.append("")
            continue
        blank_run = 0
        # Expand leading tabs cleanly to 4 spaces while preserving string literals
        idx = 0
        spaces = 0
        while idx < len(stripped_right):
            ch = stripped_right[idx]
            if ch == " ":
                spaces += 1
                idx += 1
            elif ch == "\t":
                spaces += 4
                idx += 1
            else:
                break
        # Round irregular indentation only if not already a multiple of 4 is risky;
        # preserve exact indent structure if spaces, convert tabs deterministically.
        out_lines.append((" " * spaces) + stripped_right[idx:])

    while out_lines and out_lines[-1] == "":
        out_lines.pop()
    return ("\n".join(out_lines) + "\n") if out_lines else "\n"


def format_paths(paths: list[Path], check_only: bool = False) -> tuple[list[str], bool]:
    changed: list[str] = []
    for p in paths:
        if p.is_dir():
            files = sorted(p.rglob("*.won"))
        elif p.exists():
            files = [p]
        else:
            continue
        for f in files:
            orig = f.read_text(encoding="utf-8")
            formatted = format_won_source(orig)
            if formatted != orig:
                changed.append(str(f))
                if not check_only:
                    f.write_text(formatted, encoding="utf-8")
    return changed, (len(changed) == 0 or not check_only)
