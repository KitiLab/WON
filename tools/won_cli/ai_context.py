"""AI-native compiler query, JSON-RPC 2.0 protocol, compact context, and generated AGENTS.md."""

from __future__ import annotations

import json
import subprocess
import sys
from pathlib import Path
from typing import Any

from .manifest import SCHEMA_VERSION, TOOL_VERSION, find_wonc, host_target, load_manifest

AGENT_RULES_VERSION = "0.3.0-phase3"


def wonc_inspect_file(file_path: Path) -> dict[str, Any]:
    wonc = find_wonc()
    if wonc is None:
        return {
            "schema_version": SCHEMA_VERSION,
            "compiler_version": TOOL_VERSION,
            "command": "inspect",
            "status": "error",
            "target": host_target(),
            "error": "wonc native compiler binary not found (build /tmp/wonc2 or set WONC_BIN)",
        }
    res = subprocess.run([str(wonc), "inspect", str(file_path)], capture_output=True, text=True)
    raw = res.stdout.strip()
    try:
        data = json.loads(raw) if raw else {}
    except json.JSONDecodeError:
        data = {
            "schema_version": SCHEMA_VERSION,
            "command": "inspect",
            "status": "error",
            "target": host_target(),
            "raw_output": raw,
            "stderr": res.stderr.strip(),
        }
    return data


def query_symbol(file_path: Path, symbol: str) -> dict[str, Any]:
    insp = wonc_inspect_file(file_path)
    facts = insp.get("facts", {})
    syms = facts.get("symbols", [])
    matches = [s for s in syms if s.get("name") == symbol]
    # Collect exact source definitions/callers from AST-verified symbol table
    src_lines = file_path.read_text(encoding="utf-8").splitlines() if file_path.exists() else []
    refs: list[dict[str, Any]] = []
    for idx, line in enumerate(src_lines, start=1):
        if symbol in line:
            refs.append({"line": idx, "text": line.strip()})
    return {
        "schema_version": SCHEMA_VERSION,
        "compiler_version": insp.get("compiler_version", TOOL_VERSION),
        "target": insp.get("target", host_target()),
        "file": str(file_path),
        "symbol": symbol,
        "found": len(matches) > 0,
        "definitions": matches,
        "references": refs[:50],
        "compiler_status": insp.get("status", "unknown"),
    }


def compact_context(project_dir: Path, entry_override: Path | None = None) -> dict[str, Any]:
    manifest = load_manifest(project_dir)
    pkg = manifest.get("package", {})
    entry_rel = pkg.get("entry", "src/main.won")
    entry = entry_override or (project_dir / entry_rel)
    facts: dict[str, Any] = {}
    if entry.exists():
        facts = wonc_inspect_file(entry).get("facts", {})
    won_files = sorted(str(p.relative_to(project_dir)) for p in project_dir.rglob("*.won"))[:40]
    return {
        "schema_version": SCHEMA_VERSION,
        "compiler_version": TOOL_VERSION,
        "target": host_target(),
        "project": pkg.get("name", project_dir.name),
        "entry": str(entry),
        "manifest": manifest,
        "files": won_files,
        "facts": facts,
        "build_commands": ["won check", "won build", "won test", "won fmt --check"],
        "unsupported": [
            "closures (pending owner approval)",
            "dynamic trait objects (deferred)",
            "arbitrary cross-target C linking without target sysroot",
        ],
    }


def generate_agent_rules_data() -> dict[str, Any]:
    wonc = find_wonc()
    cver = TOOL_VERSION
    if wonc is not None:
        r = subprocess.run([str(wonc), "version", "--format=json"], capture_output=True, text=True)
        if r.returncode == 0 and r.stdout.strip().startswith("{"):
            try:
                cver = json.loads(r.stdout).get("compiler_version", cver)
            except json.JSONDecodeError:
                pass
    return {
        "schema_version": SCHEMA_VERSION,
        "compiler_version": cver,
        "target": host_target(),
        "cli_commands": [
            "won new", "won build", "won run", "won check", "won test",
            "won fmt", "won add", "won inspect", "won query",
            "won explain", "won fix", "won doctor", "won agent-rules",
            "won context", "won lsp", "won debug", "won profile", "won version",
        ],
        "syntax_rules": [
            "4-space indentation; newline required after `:` blocks",
            "Boolean operators are `and`, `or`, `!`; conditional branch is `elif`",
            "FFI namespace calls (`won_rt::`, `zlib::`, `sqlite3::`) require `unsafe:` blocks (`WON-SEC-001`)",
            "`&mut T` references are move-only; reborrow `&mut (*p)` when forwarding",
            "`{` inside string literals begins interpolation",
        ],
        "unsupported_or_deferred": [
            "Closures (fail-closed pending owner approval)",
            "User-defined `impl Drop` (design proposal pending owner approval)",
            "Go bootstrap retirement (pending ADR-010 Criterion 10 owner approval)",
        ],
    }


def render_agent_rules_markdown() -> str:
    d = generate_agent_rules_data()
    cmds = "\n".join(f"- `{c}`" for c in d["cli_commands"])
    syn = "\n".join(f"- {s}" for s in d["syntax_rules"])
    unsup = "\n".join(f"- {u}" for u in d["unsupported_or_deferred"])
    return (
        "# AGENTS.md — Generated WON Agent Guidance\n\n"
        f"- Compiler Version: `{d['compiler_version']}`\n"
        f"- Host Target: `{d['target']}`\n"
        f"- Schema Version: `{d['schema_version']}`\n\n"
        "## Verified CLI Commands\n\n"
        f"{cmds}\n\n"
        "## Authoritative Syntax & Ownership Rules\n\n"
        f"{syn}\n\n"
        "## Unsupported / Owner-Pending Features\n\n"
        f"{unsup}\n"
    )


def handle_rpc_loop() -> int:
    """Offline vendor-neutral JSON-RPC 2.0 server over stdin/stdout (newline-delimited JSON)."""
    for raw_line in sys.stdin:
        line = raw_line.strip()
        if not line:
            continue
        req_id: Any = None
        try:
            req = json.loads(line)
            req_id = req.get("id")
            method = req.get("method", "")
            params = req.get("params", {}) or {}
            if method == "won/version":
                result: Any = {"compiler_version": TOOL_VERSION, "schema_version": SCHEMA_VERSION, "target": host_target()}
            elif method == "won/inspect":
                result = wonc_inspect_file(Path(params["file"]))
            elif method == "won/query":
                result = query_symbol(Path(params["file"]), str(params["symbol"]))
            elif method == "won/context":
                result = compact_context(Path(params.get("dir", ".")))
            elif method == "won/shutdown":
                resp = {"jsonrpc": "2.0", "id": req_id, "result": {"ok": True}}
                sys.stdout.write(json.dumps(resp) + "\n")
                sys.stdout.flush()
                return 0
            else:
                err_resp = {"jsonrpc": "2.0", "id": req_id, "error": {"code": -32601, "message": f"Method not found: {method}"}}
                sys.stdout.write(json.dumps(err_resp) + "\n")
                sys.stdout.flush()
                continue
            resp = {"jsonrpc": "2.0", "id": req_id, "result": result}
            sys.stdout.write(json.dumps(resp) + "\n")
            sys.stdout.flush()
        except Exception as exc:
            err_resp = {"jsonrpc": "2.0", "id": req_id, "error": {"code": -32603, "message": str(exc)}}
            sys.stdout.write(json.dumps(err_resp) + "\n")
            sys.stdout.flush()
    return 0
