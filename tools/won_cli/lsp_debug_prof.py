"""LSP server foundation (`won lsp`), Debugger adapter (`won debug`), Profiler (`won profile`)."""

from __future__ import annotations

import json
import os
import platform
import resource
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path
from typing import Any
from urllib.parse import unquote, urlparse

from .ai_context import wonc_inspect_file
from .formatter import format_won_source
from .manifest import SCHEMA_VERSION, TOOL_VERSION, find_wonc, host_target


MAX_LSP_BYTES = 16 * 1024 * 1024


def _uri_to_path(uri: str) -> Path:
    if uri.startswith("file://"):
        parsed = urlparse(uri)
        return Path(unquote(parsed.path))
    return Path(uri)


def _confined_path(uri: str, workspace_roots: list[Path]) -> Path | None:
    if not uri:
        return None
    try:
        resolved = _uri_to_path(uri).resolve()
    except (OSError, ValueError):
        return None
    for root in workspace_roots:
        try:
            if resolved.is_relative_to(root):
                return resolved
        except ValueError:
            continue
    return None


def _safe_read_workspace_file(uri: str, docs: dict[str, str], workspace_roots: list[Path]) -> str:
    if uri in docs:
        return docs[uri]
    path = _confined_path(uri, workspace_roots)
    if path is None or not path.is_file():
        return ""
    try:
        return path.read_text(encoding="utf-8")
    except (OSError, UnicodeDecodeError):
        return ""


def _inspect_doc_or_confined(uri: str, docs: dict[str, str], workspace_roots: list[Path]) -> dict[str, Any]:
    if uri in docs:
        with tempfile.NamedTemporaryFile("w", suffix=".won", delete=False, encoding="utf-8") as tf:
            tf.write(docs[uri])
            tmp_p = Path(tf.name)
        try:
            return wonc_inspect_file(tmp_p)
        finally:
            tmp_p.unlink(missing_ok=True)
    path = _confined_path(uri, workspace_roots)
    return wonc_inspect_file(path) if (path is not None and path.is_file()) else {}


def _send_lsp(msg: dict[str, Any]) -> None:
    body = json.dumps(msg).encode("utf-8")
    header = f"Content-Length: {len(body)}\r\n\r\n".encode("ascii")
    sys.stdout.buffer.write(header + body)
    sys.stdout.buffer.flush()


def _read_lsp() -> dict[str, Any] | None:
    headers: dict[str, str] = {}
    while True:
        line = sys.stdin.buffer.readline(8192)
        if not line:
            return None
        s = line.decode("ascii", errors="replace").strip()
        if s == "":
            break
        if ":" in s:
            k, v = s.split(":", 1)
            headers[k.strip().lower()] = v.strip()
    try:
        length = int(headers.get("content-length", "0"))
    except ValueError:
        return None
    if length <= 0 or length > MAX_LSP_BYTES:
        return None
    payload = sys.stdin.buffer.read(length)
    if not payload or len(payload) < length:
        return None
    try:
        obj = json.loads(payload.decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError):
        return None
    return obj if isinstance(obj, dict) else None


def _publish_diag(uri: str, text: str) -> None:
    path = _uri_to_path(uri)
    wonc = find_wonc()
    diags: list[dict[str, Any]] = []
    if wonc is not None and path.exists():
        # Run real compiler check (on temp file if modified in-memory vs disk)
        with tempfile.NamedTemporaryFile("w", suffix=".won", delete=False, encoding="utf-8") as tf:
            tf.write(text)
            tmp_p = Path(tf.name)
        try:
            r = subprocess.run([str(wonc), "check", "--format=json", str(tmp_p)], capture_output=True, text=True)
            if r.stdout.strip().startswith("{"):
                data = json.loads(r.stdout)
                if data.get("status") != "ok":
                    ln = max(0, int(data.get("first_line", 1)) - 1)
                    col = max(0, int(data.get("first_col", 1)) - 1)
                    diags.append({
                        "range": {"start": {"line": ln, "character": col}, "end": {"line": ln, "character": col + 1}},
                        "severity": 1,
                        "source": "wonc",
                        "message": f"Compilation diagnostic at line {ln + 1}, col {col + 1}",
                    })
        finally:
            tmp_p.unlink(missing_ok=True)
    _send_lsp({
        "jsonrpc": "2.0",
        "method": "textDocument/publishDiagnostics",
        "params": {"uri": uri, "diagnostics": diags},
    })


def run_lsp() -> int:
    docs: dict[str, str] = {}
    workspace_roots: list[Path] = [Path.cwd().resolve()]
    shutdown_req = False
    while True:
        msg = _read_lsp()
        if msg is None:
            return 0
        method = msg.get("method", "")
        req_id = msg.get("id")
        params = msg.get("params", {}) or {}

        if method == "initialize":
            init_roots: list[Path] = []
            for wf in params.get("workspaceFolders") or []:
                if isinstance(wf, dict) and isinstance(wf.get("uri"), str):
                    try:
                        init_roots.append(_uri_to_path(wf["uri"]).resolve())
                    except (OSError, ValueError):
                        pass
            if isinstance(params.get("rootUri"), str) and params["rootUri"]:
                try:
                    init_roots.append(_uri_to_path(params["rootUri"]).resolve())
                except (OSError, ValueError):
                    pass
            elif isinstance(params.get("rootPath"), str) and params["rootPath"]:
                try:
                    init_roots.append(Path(params["rootPath"]).resolve())
                except (OSError, ValueError):
                    pass
            if init_roots:
                workspace_roots = init_roots
            _send_lsp({
                "jsonrpc": "2.0",
                "id": req_id,
                "result": {
                    "capabilities": {
                        "textDocumentSync": 1,
                        "hoverProvider": True,
                        "definitionProvider": True,
                        "documentSymbolProvider": True,
                        "documentFormattingProvider": True,
                    },
                    "serverInfo": {"name": "won-lsp", "version": TOOL_VERSION},
                },
            })
        elif method == "initialized":
            continue
        elif method == "textDocument/didOpen":
            td = params.get("textDocument", {})
            uri = td.get("uri", "")
            text = td.get("text", "")
            docs[uri] = text
            _publish_diag(uri, text)
        elif method == "textDocument/didChange":
            td = params.get("textDocument", {})
            uri = td.get("uri", "")
            changes = params.get("contentChanges", [])
            if changes:
                docs[uri] = changes[-1].get("text", docs.get(uri, ""))
            _publish_diag(uri, docs.get(uri, ""))
        elif method == "textDocument/documentSymbol":
            uri = (params.get("textDocument") or {}).get("uri", "")
            insp = _inspect_doc_or_confined(uri, docs, workspace_roots)
            syms = insp.get("facts", {}).get("symbols", [])
            out_syms = []
            for s in syms:
                kind_num = 12 if s.get("kind") == "fn" else (23 if s.get("kind") == "struct" else 10)
                out_syms.append({
                    "name": s.get("name", ""),
                    "kind": kind_num,
                    "location": {
                        "uri": uri,
                        "range": {"start": {"line": 0, "character": 0}, "end": {"line": 0, "character": 0}},
                    },
                })
            _send_lsp({"jsonrpc": "2.0", "id": req_id, "result": out_syms})
        elif method == "textDocument/hover":
            uri = (params.get("textDocument") or {}).get("uri", "")
            path = _confined_path(uri, workspace_roots)
            pos = params.get("position", {})
            ln = int(pos.get("line", 0))
            ch = int(pos.get("character", 0))
            text = _safe_read_workspace_file(uri, docs, workspace_roots)
            lines = text.splitlines()
            word = ""
            if 0 <= ln < len(lines):
                row = lines[ln]
                l_idx, r_idx = ch, ch
                while l_idx > 0 and (row[l_idx - 1].isalnum() or row[l_idx - 1] == "_"):
                    l_idx -= 1
                while r_idx < len(row) and (row[r_idx].isalnum() or row[r_idx] == "_"):
                    r_idx += 1
                word = row[l_idx:r_idx]
            insp = _inspect_doc_or_confined(uri, docs, workspace_roots)
            syms = {s.get("name"): s for s in insp.get("facts", {}).get("symbols", [])}
            info = syms.get(word)
            content = (
                f"`{info['kind']} {word}` (arity {info.get('arity', 0)})"
                if info
                else f"WON document target `{host_target()}`"
            )
            _send_lsp({"jsonrpc": "2.0", "id": req_id, "result": {"contents": {"kind": "markdown", "value": content}}})
        elif method == "textDocument/definition":
            uri = (params.get("textDocument") or {}).get("uri", "")
            _ = _safe_read_workspace_file(uri, docs, workspace_roots)
            loc = {"uri": uri, "range": {"start": {"line": 0, "character": 0}, "end": {"line": 0, "character": 0}}}
            _send_lsp({"jsonrpc": "2.0", "id": req_id, "result": loc})
        elif method == "textDocument/formatting":
            uri = (params.get("textDocument") or {}).get("uri", "")
            text = _safe_read_workspace_file(uri, docs, workspace_roots)
            formatted = format_won_source(text)
            lines = text.splitlines(keepends=True)
            edits = []
            if formatted != text:
                edits.append({
                    "range": {"start": {"line": 0, "character": 0}, "end": {"line": len(lines) + 1, "character": 0}},
                    "newText": formatted,
                })
            _send_lsp({"jsonrpc": "2.0", "id": req_id, "result": edits})
        elif method == "shutdown":
            shutdown_req = True
            _send_lsp({"jsonrpc": "2.0", "id": req_id, "result": None})
        elif method == "exit":
            return 0 if shutdown_req else 1
        elif req_id is not None:
            _send_lsp({"jsonrpc": "2.0", "id": req_id, "result": None})


def run_debug(entry: Path, batch: bool = False, json_mode: bool = False) -> int:
    wonc = find_wonc()
    if wonc is None:
        print("won debug error: wonc native compiler not found", file=sys.stderr)
        return 1
    with tempfile.TemporaryDirectory(prefix="won_dbg_") as td:
        bin_path = Path(td) / entry.stem
        b = subprocess.run([str(wonc), "build", "--allow-unverified-ownership", "--debug", "-o", str(bin_path), str(entry)], capture_output=True, text=True)
        if b.returncode != 0:
            sys.stderr.write(b.stdout + b.stderr)
            return 1

        dbg = shutil.which("lldb") if platform.system().lower() == "darwin" else (shutil.which("gdb") or shutil.which("lldb"))
        if dbg is None:
            if json_mode:
                print(json.dumps({
                    "schema_version": SCHEMA_VERSION,
                    "compiler_version": TOOL_VERSION,
                    "command": "debug",
                    "target": host_target(),
                    "status": "unavailable",
                    "error": "native debugger (lldb/gdb) not found in PATH",
                }, indent=2))
            else:
                print("won debug error: native debugger (lldb/gdb) not found in PATH", file=sys.stderr)
            return 1

        if not batch and not json_mode:
            return subprocess.call([dbg, str(bin_path)])

        if Path(dbg).name.startswith("lldb"):
            cmd = [dbg, "--batch", "-o", "b main", "-o", "run", "-o", "bt", "-o", "continue", "--", str(bin_path)]
        else:
            cmd = [dbg, "-batch", "-ex", "b main", "-ex", "run", "-ex", "bt", "-ex", "continue", str(bin_path)]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if json_mode:
            print(json.dumps({
                "schema_version": SCHEMA_VERSION,
                "compiler_version": TOOL_VERSION,
                "command": "debug",
                "target": host_target(),
                "debugger": dbg,
                "entry": str(entry),
                "c_file": f"{bin_path}.won.c",
                "exit_code": r.returncode,
                "output": r.stdout,
                "stderr": r.stderr,
            }, indent=2))
        else:
            sys.stdout.write(r.stdout)
            sys.stderr.write(r.stderr)
        return 0 if r.returncode == 0 else 1


def run_profile(entry: Path, runs: int = 5, json_mode: bool = False) -> int:
    wonc = find_wonc()
    if wonc is None:
        print("won profile error: wonc native compiler not found", file=sys.stderr)
        return 1
    with tempfile.TemporaryDirectory(prefix="won_prof_") as td:
        bin_path = Path(td) / entry.stem
        t_build0 = time.perf_counter()
        b = subprocess.run([str(wonc), "build", "--allow-unverified-ownership", "--release", "-o", str(bin_path), str(entry)], capture_output=True, text=True)
        build_s = time.perf_counter() - t_build0
        if b.returncode != 0:
            sys.stderr.write(b.stdout + b.stderr)
            return 1

        times: list[float] = []
        last_rc = 0
        for _ in range(max(1, runs)):
            t0 = time.perf_counter()
            r = subprocess.run([str(bin_path)], capture_output=True)
            times.append(time.perf_counter() - t0)
            last_rc = r.returncode

        max_rss = resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss
        rep = {
            "schema_version": SCHEMA_VERSION,
            "compiler_version": TOOL_VERSION,
            "command": "profile",
            "target": host_target(),
            "entry": str(entry),
            "runs": runs,
            "build_seconds": round(build_s, 6),
            "min_run_seconds": round(min(times), 6),
            "mean_run_seconds": round(sum(times) / len(times), 6),
            "max_run_seconds": round(max(times), 6),
            "child_max_rss": max_rss,
            "last_exit_code": last_rc,
            "native_profiler_hint": "sample" if platform.system().lower() == "darwin" else "perf",
        }
        if json_mode:
            print(json.dumps(rep, indent=2))
        else:
            print(f"won profile: target={rep['target']} build={rep['build_seconds']:.4f}s mean_run={rep['mean_run_seconds']:.6f}s max_rss={max_rss}")
        return 0
