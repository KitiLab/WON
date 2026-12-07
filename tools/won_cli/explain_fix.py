"""Diagnostic explanations (`won explain`) and source-aware safe fixes (`won fix`)."""

from __future__ import annotations

import re
from pathlib import Path
from typing import Any

DIAGNOSTIC_DB: dict[str, dict[str, str]] = {
    "WON-SEC-001": {
        "title": "FFI call requires explicit unsafe block",
        "severity": "error",
        "rule": "ADR-006 / security-model.md: C FFI namespace calls must reside inside an explicit `unsafe:` block.",
        "example_bad": "let p = won_rt::won_rt_alloc(8 as u64)",
        "example_good": "var p: *mut unit\nunsafe:\n    p = won_rt::won_rt_alloc(8 as u64)",
        "spec_ref": "docs/language-spec/c-interop-and-unsafe.md",
    },
    "WON-MEM-001": {
        "title": "Use of moved value",
        "severity": "error",
        "rule": "ADR-011: Non-Copy values (including `&mut T` references and owning buffers) transfer ownership on move.",
        "example_bad": "consume(buf)\nconsume(buf)",
        "example_good": "use_ref(&buf)\nconsume(buf)",
        "spec_ref": "docs/language-spec/ownership-and-borrowing.md",
    },
    "WON-MEM-004": {
        "title": "Conflicting mutable and shared/mutable borrow (NLL)",
        "severity": "error",
        "rule": "ADR-011: At most one active `&mut T` or arbitrary `&T` readers may exist concurrently.",
        "example_bad": "let r = &v\nlet m = &mut v\nuse_ref(r)",
        "example_good": "let r = &v\nuse_ref(r)\nlet m = &mut v",
        "spec_ref": "docs/language-spec/ownership-and-borrowing.md",
    },
    "WON-SYN-001": {
        "title": "Invalid indentation or Python-style block syntax",
        "severity": "error",
        "rule": "ADR-007: WON uses 4-space indentation, `and`/`or` boolean ops, `elif`, and newline after `:`.",
        "example_bad": "if a && b: return 1",
        "example_good": "if a and b:\n    return 1",
        "spec_ref": "docs/language-spec/syntax-and-grammar.md",
    },
    "WON-ERR-002": {
        "title": "Incompatible error type for `?` propagation",
        "severity": "error",
        "rule": "error-handling.md: `?` requires matching or explicitly convertible error type.",
        "example_bad": "let v = parse_i64(s)?  # inside Result<i64, MyErr> without From",
        "example_good": "let v = parse_i64(s)   # handle Result explicitly or match variant",
        "spec_ref": "docs/language-spec/error-handling.md",
    },
    "WON-GEN-002": {
        "title": "Construct not supported by current C11 backend gate",
        "severity": "error",
        "rule": "ADR-001 / phase-2a.2-backend-capability-matrix.md: Fail-closed gate prevents unsound C11 lowering.",
        "example_bad": "# unsupported language construct",
        "example_good": "# use approved core constructs documented in docs/ai/WON-AI-GUIDE.md",
        "spec_ref": "docs/compiler/phase-2a.2-backend-capability-matrix.md",
    },
}


def explain_code(code: str) -> dict[str, Any] | None:
    key = code.strip().upper()
    if key not in DIAGNOSTIC_DB:
        return None
    entry = dict(DIAGNOSTIC_DB[key])
    entry["code"] = key
    return entry


def suggest_fixes(file_path: Path) -> list[dict[str, Any]]:
    """Inspects a WON source file and returns conservative, span-accurate fix patches."""
    text = file_path.read_text(encoding="utf-8")
    lines = text.splitlines(keepends=True)
    fixes: list[dict[str, Any]] = []
    in_unsafe_indent = -1

    for idx, line in enumerate(lines, start=1):
        stripped = line.lstrip(" \t")
        indent = len(line) - len(stripped)
        if in_unsafe_indent >= 0 and stripped.strip() != "" and indent <= in_unsafe_indent:
            in_unsafe_indent = -1

        if "\t" in line[:indent]:
            new_line = line[:indent].replace("\t", "    ") + line[indent:]
            fixes.append({
                "file": str(file_path),
                "line": idx,
                "code": "WON-SYN-001",
                "confidence": "machine-applicable",
                "reason": "Replace leading tabs with 4-space indentation",
                "old_text": line.rstrip("\n"),
                "new_text": new_line.rstrip("\n"),
            })

        if stripped.startswith("unsafe:"):
            in_unsafe_indent = indent
            continue

        # Conservative FFI unsafe wrapping when won_rt:: / zlib:: / sqlite3:: is outside unsafe
        if in_unsafe_indent < 0 and re.search(r"\b(won_rt|zlib|sqlite3)::", stripped):
            pad = " " * indent
            fixes.append({
                "file": str(file_path),
                "line": idx,
                "code": "WON-SEC-001",
                "confidence": "machine-applicable",
                "reason": "Wrap direct C FFI call inside explicit `unsafe:` block",
                "old_text": line.rstrip("\n"),
                "new_text": f"{pad}unsafe:\n{pad}    {stripped.rstrip()}",
            })

        # Conservative C boolean operators outside string literals
        if '"' not in line and (" && " in line or " || " in line):
            new_line = line.replace(" && ", " and ").replace(" || ", " or ")
            fixes.append({
                "file": str(file_path),
                "line": idx,
                "code": "WON-SYN-001",
                "confidence": "machine-applicable",
                "reason": "Replace `&&`/`||` with canonical WON `and`/`or`",
                "old_text": line.rstrip("\n"),
                "new_text": new_line.rstrip("\n"),
            })

    return fixes


def apply_fixes(file_path: Path, fixes: list[dict[str, Any]]) -> bool:
    if not fixes:
        return False
    lines = file_path.read_text(encoding="utf-8").splitlines()
    by_line = {f["line"]: f["new_text"] for f in fixes}
    out: list[str] = []
    for idx, line in enumerate(lines, start=1):
        out.append(by_line.get(idx, line))
    file_path.write_text("\n".join(out) + "\n", encoding="utf-8")
    return True
