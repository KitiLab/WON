#!/usr/bin/env python3
"""v2.0 Embedded Python v2 `.pyi` stub generator (tools/pyi_stub_gen.py).

Parses Python `.pyi` type stubs and emits strongly typed WON embedded CPython wrappers.
"""

from __future__ import annotations

import argparse
import ast
import sys
from pathlib import Path

TYPE_MAP = {
    "int": "i64",
    "float": "f64",
    "bool": "bool",
    "str": "&str",
}


def map_ann(node: ast.AST | None) -> str:
    if isinstance(node, ast.Name) and node.id in TYPE_MAP:
        return TYPE_MAP[node.id]
    return "i64"


def generate_won_from_pyi(pyi_path: Path, module_name: str) -> str:
    tree = ast.parse(pyi_path.read_text(encoding="utf-8"), filename=str(pyi_path))
    lines = [
        "import std::python::cpython",
        "import std::strings::string",
        "",
        f"// Auto-generated strongly typed WON Python wrapper from {pyi_path.name} via tools/pyi_stub_gen.py",
        "",
    ]
    fn_count = 0
    for node in tree.body:
        if not isinstance(node, ast.FunctionDef):
            continue
        ret_t = map_ann(node.returns)
        if ret_t != "i64":
            continue
        params: list[tuple[str, str]] = []
        for arg in node.args.args:
            params.append((arg.arg, map_ann(arg.annotation)))
        sig_params = ", ".join(f"{n}: {t}" for n, t in params)
        lines.append(f"pub fn {node.name}({sig_params}) -> i64:")
        lines.append(f"    let _ = cpython::run(\"import {module_name}\")")
        lines.append(f"    var expr = string::string_from(\"{module_name}.{node.name}(\")")
        for idx, (pname, ptype) in enumerate(params):
            if idx > 0:
                lines.append("    let _ = string::string_push_str(&mut expr, \", \")")
            if ptype == "i64":
                lines.append(f"    let _ = string::string_push_i64(&mut expr, {pname})")
            elif ptype == "f64":
                lines.append(f"    let _ = string::string_push_f64(&mut expr, {pname})")
            elif ptype == "bool":
                lines.append(f"    let _ = string::string_push_bool(&mut expr, {pname})")
            else:
                lines.append("    let _ = string::string_push_str(&mut expr, \"'\")")
                lines.append(f"    let _ = string::string_push_str(&mut expr, {pname})")
                lines.append("    let _ = string::string_push_str(&mut expr, \"'\")")
        lines.append("    let _ = string::string_push_str(&mut expr, \")\")")
        lines.append("    return cpython::eval_i64(expr.as_str(), 0)")
        lines.append("")
        fn_count += 1
    if fn_count == 0:
        raise ValueError(f"No supported typed functions found in {pyi_path}")
    return "\n".join(lines)


def main() -> int:
    ap = argparse.ArgumentParser(description="Generate strongly-typed WON bindings from a Python .pyi stub")
    ap.add_argument("--pyi", required=True, help="Input .pyi file path")
    ap.add_argument("--module", required=True, help="Python module name (e.g. math)")
    ap.add_argument("--out", required=True, help="Output .won file path")
    args = ap.parse_args()

    code = generate_won_from_pyi(Path(args.pyi), args.module)
    out_path = Path(args.out)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(code, encoding="utf-8")
    print(f"[PASS] pyi_stub_gen: generated {out_path} from {args.pyi}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
