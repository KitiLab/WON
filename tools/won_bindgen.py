#!/usr/bin/env python3
"""WON C Header -> WON FFI Binding Generator (`won bindgen`).

Deterministically parses C headers (.h) for #define integer constants and
function prototypes, emitting clean WON FFI bindings with a SHA-256 header
fingerprint and explicit file:line warnings for any unsupported or skipped C
constructs (structs, typedefs, enums, unions, function pointers, variadics,
non-integer macros).
"""

from __future__ import annotations

import argparse
import hashlib
import re
import sys
from pathlib import Path

C_TYPE_MAP = {
    "void": "unit",
    "char": "i8",
    "signed char": "i8",
    "unsigned char": "u8",
    "short": "i16",
    "unsigned short": "u16",
    "int": "i32",
    "unsigned int": "u32",
    "unsigned": "u32",
    "long": "i64",
    "long long": "i64",
    "unsigned long": "u64",
    "unsigned long long": "u64",
    "size_t": "u64",
    "ssize_t": "i64",
    "int8_t": "i8",
    "uint8_t": "u8",
    "int16_t": "i16",
    "uint16_t": "u16",
    "int32_t": "i32",
    "uint32_t": "u32",
    "int64_t": "i64",
    "uint64_t": "u64",
    "float": "f32",
    "double": "f64",
    "bool": "bool",
    "_Bool": "bool",
}

DEFINE_INT_RE = re.compile(r"^\s*#\s*define\s+([A-Za-z_][A-Za-z0-9_]*)\s+(-?(?:0x[0-9A-Fa-f]+|[0-9]+))\s*$")
DEFINE_ANY_RE = re.compile(r"^\s*#\s*define\s+([A-Za-z_][A-Za-z0-9_]*)\b(.*)$")
FN_PTR_RE = re.compile(r"\(\s*\*\s*[A-Za-z_][A-Za-z0-9_]*\s*\)\s*\(")
FN_PROTO_RE = re.compile(
    r"^\s*(?:extern\s+)?([A-Za-z_][A-Za-z0-9_\s\*]*?)\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(([^)]*)\)\s*;"
)


def _strip_comments_preserve_lines(text: str) -> str:
    def _repl(m: re.Match[str]) -> str:
        return "\n" * m.group(0).count("\n")
    text = re.sub(r"/\*.*?\*/", _repl, text, flags=re.S)
    text = re.sub(r"//[^\n]*", "", text)
    return text


def map_c_type(raw: str) -> str:
    t = " ".join(raw.replace("\n", " ").split())
    if "*" in t:
        is_const = "const" in t.split()
        base = t.replace("const", "").replace("*", "").strip()
        wbase = C_TYPE_MAP.get(base, "u8" if base == "void" else base)
        return f"*const {wbase}" if is_const else f"*mut {wbase}"
    t_nc = t.replace("const ", "").strip()
    return C_TYPE_MAP.get(t_nc, t_nc)


def generate_bindings(header_path: Path) -> tuple[str, list[str]]:
    raw = header_path.read_bytes()
    sha = hashlib.sha256(raw).hexdigest()
    text = _strip_comments_preserve_lines(raw.decode("utf-8", errors="replace"))

    consts: list[tuple[str, str]] = []
    funcs: list[tuple[str, list[tuple[str, str]], str]] = []
    warnings: list[str] = []
    brace_depth = 0

    for lineno, line in enumerate(text.splitlines(), start=1):
        stripped = line.strip()
        if not stripped:
            continue
        loc = f"{header_path.name}:{lineno}"

        if brace_depth > 0:
            brace_depth += stripped.count("{") - stripped.count("}")
            if brace_depth < 0:
                brace_depth = 0
            continue

        if re.match(r"^\s*(?:typedef\s+)?union\b", line):
            warnings.append(f"{loc}: unsupported C union skipped: {stripped[:80]}")
            brace_depth += stripped.count("{") - stripped.count("}")
            continue
        if re.match(r"^\s*(?:typedef\s+)?struct\b", line) and not FN_PROTO_RE.match(line):
            warnings.append(f"{loc}: unsupported C struct declaration skipped: {stripped[:80]}")
            brace_depth += stripped.count("{") - stripped.count("}")
            continue
        if re.match(r"^\s*(?:typedef\s+)?enum\b", line):
            warnings.append(f"{loc}: unsupported C enum declaration skipped: {stripped[:80]}")
            brace_depth += stripped.count("{") - stripped.count("}")
            continue
        if re.match(r"^\s*typedef\b", line):
            warnings.append(f"{loc}: unsupported C typedef skipped: {stripped[:80]}")
            brace_depth += stripped.count("{") - stripped.count("}")
            continue
        if FN_PTR_RE.search(line):
            warnings.append(f"{loc}: unsupported C function pointer skipped: {stripped[:80]}")
            continue

        m = DEFINE_INT_RE.match(line)
        if m:
            consts.append((m.group(1), m.group(2)))
            continue
        dm = DEFINE_ANY_RE.match(line)
        if dm:
            rest = dm.group(2).strip()
            # Header guard `#define FOO_H` has empty body; skip silently
            if rest:
                warnings.append(f"{loc}: non-integer #define macro skipped: {stripped[:80]}")
            continue

        fm = FN_PROTO_RE.match(line)
        if fm:
            ret_raw, name, params_raw = fm.group(1), fm.group(2), fm.group(3).strip()
            if "..." in params_raw:
                warnings.append(f"{loc}: variadic C function skipped: {name}(...)")
                continue
            params: list[tuple[str, str]] = []
            if params_raw and params_raw != "void":
                for idx, part in enumerate(params_raw.split(",")):
                    part = part.strip()
                    if not part:
                        continue
                    pm = re.match(r"^(.*?)([A-Za-z_][A-Za-z0-9_]*)$", part)
                    if pm and pm.group(1).strip():
                        ptype = map_c_type(pm.group(1))
                        pname = pm.group(2)
                    else:
                        ptype = map_c_type(part)
                        pname = f"arg{idx}"
                    params.append((pname, ptype))
            funcs.append((name, params, map_c_type(ret_raw)))
            continue

        if stripped.startswith("#"):
            continue
        if "{" in stripped:
            brace_depth += stripped.count("{") - stripped.count("}")
            warnings.append(f"{loc}: unsupported C block declaration skipped: {stripped[:80]}")
        elif ";" in stripped:
            warnings.append(f"{loc}: unrecognized C declaration skipped: {stripped[:80]}")

    out = [
        f"// Auto-generated by `won bindgen` (4.6.Z-nova)",
        f"// Source header: {header_path.name}",
        f"// Header SHA-256: {sha}",
        f'#import "{header_path.name}"',
        "",
    ]
    for w in warnings:
        out.append(f"// [bindgen warning] {w}")
    if warnings:
        out.append("")
    for cname, cval in consts:
        out.append(f"pub const {cname}: i64 = {cval}")
    if consts:
        out.append("")
    for fname, params, ret in funcs:
        pstr = ", ".join(f"{pn}: {pt}" for pn, pt in params)
        astr = ", ".join(pn for pn, _ in params)
        ret_sig = "" if ret == "unit" else f" -> {ret}"
        out.append(f"pub fn {fname}({pstr}){ret_sig}:")
        out.append("    unsafe:")
        if ret == "unit":
            out.append(f"        {fname}({astr})")
        else:
            out.append(f"        return {fname}({astr})")
        out.append("")
    return "\n".join(out) + "\n", warnings


def main() -> int:
    ap = argparse.ArgumentParser(description="Generate WON FFI bindings from a C header file.")
    ap.add_argument("header", help="Path to C .h header file")
    ap.add_argument("-o", "--output", help="Output .won path (prints to stdout if omitted)")
    args = ap.parse_args()

    hp = Path(args.header)
    if not hp.is_file():
        print(f"won bindgen error: header not found: {args.header}", file=sys.stderr)
        return 1

    code, warnings = generate_bindings(hp)
    if args.output:
        Path(args.output).write_text(code, encoding="utf-8")
        print(f"won bindgen: wrote {args.output} ({len(code)} bytes, {len(warnings)} warnings)")
    else:
        print(code, end="")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
