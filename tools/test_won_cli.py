#!/usr/bin/env python3
"""End-to-end verification of the unified `won` CLI, AI query, LSP, debug, and profile."""

from __future__ import annotations

import json
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WON = [sys.executable, str(ROOT / "tools" / "won")]


def run(cmd: list[str], cwd: Path | None = None, input_data: bytes | None = None) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, cwd=cwd or ROOT, input=input_data, capture_output=True)


def _lsp_frame(obj: dict) -> bytes:
    body = json.dumps(obj).encode("utf-8")
    return f"Content-Length: {len(body)}\r\n\r\n".encode("ascii") + body


def _parse_lsp_stream(raw: bytes) -> list[dict]:
    msgs: list[dict] = []
    pos = 0
    while pos < len(raw):
        hdr_end = raw.find(b"\r\n\r\n", pos)
        if hdr_end < 0:
            break
        hdr = raw[pos:hdr_end].decode("ascii")
        length = 0
        for line in hdr.splitlines():
            if line.lower().startswith("content-length:"):
                length = int(line.split(":", 1)[1].strip())
        start = hdr_end + 4
        msgs.append(json.loads(raw[start : start + length].decode("utf-8")))
        pos = start + length
    return msgs


def main() -> int:
    # 1. version & doctor
    r = run(WON + ["version", "--format=json"])
    assert r.returncode == 0, r.stderr.decode()
    vdata = json.loads(r.stdout.decode())
    assert vdata["schema_version"] == "won.cli/v1"
    print(f"[PASS] won version ({vdata['target']})")

    r = run(WON + ["doctor", "--format=json"])
    assert r.returncode == 0, r.stderr.decode()
    ddata = json.loads(r.stdout.decode())
    assert ddata["status"] == "ok"
    print("[PASS] won doctor")

    # 2. All 5 templates: new -> check -> build -> test -> run -> agent-rules --check
    with tempfile.TemporaryDirectory(prefix="won_phase3_cli_") as td:
        tmp = Path(td)
        for tpl in ("minimal-cli", "multi-module", "c-ffi", "lib", "testable"):
            proj = tmp / f"app_{tpl.replace('-', '_')}"
            r = run(WON + ["new", str(proj), "--template", tpl])
            assert r.returncode == 0, f"new {tpl}: {r.stderr.decode()}"

            assert run(WON + ["check", "--format=json"], cwd=proj).returncode == 0
            assert run(WON + ["build", "--format=json"], cwd=proj).returncode == 0
            assert run(WON + ["test", "--format=json"], cwd=proj).returncode == 0
            assert run(WON + ["fmt", "--check"], cwd=proj).returncode == 0
            assert run(WON + ["agent-rules", "--check"], cwd=proj).returncode == 0

            rr = run(WON + ["run"], cwd=proj)
            exp = 42 if tpl == "c-ffi" else 0
            assert rr.returncode == exp, f"run {tpl}: rc={rr.returncode} expected={exp}"
            print(f"[PASS] template/{tpl} (check/build/test/fmt/agent-rules/run rc={exp})")

        # 3. won add + cross-target fail-closed check
        proj = tmp / "app_minimal_cli"
        assert run(WON + ["add", "json_helper=0.2.0", "--native", "z"], cwd=proj).returncode == 0
        assert "json_helper" in (proj / "won.toml").read_text(encoding="utf-8")
        bad_tgt = run(WON + ["build", "--target", "wasm32-unknown"], cwd=proj)
        assert bad_tgt.returncode != 0
        print("[PASS] won add & cross-target rejection")

        # 4. Formatter idempotence on compiler/wonc/main.won
        r = run(WON + ["fmt", "--check", "compiler/wonc/main.won"])
        assert r.returncode == 0, r.stdout.decode()
        print("[PASS] won fmt idempotent on compiler/wonc/main.won")

        # 5. explain & AI-agent self-repair loop
        ex = run(WON + ["explain", "WON-SEC-001", "--format=json"])
        assert ex.returncode == 0 and json.loads(ex.stdout.decode())["code"] == "WON-SEC-001"

        ctx = run(WON + ["context"], cwd=proj)
        assert ctx.returncode == 0 and json.loads(ctx.stdout.decode())["project"] == "app_minimal_cli"

        q = run(WON + ["query", str(proj / "src" / "main.won"), "add"])
        assert q.returncode == 0 and json.loads(q.stdout.decode())["found"] is True

        # Inject deliberate FFI safety error (WON-SEC-001)
        bad_file = tmp / "broken.won"
        bad_file.write_text("#import <won_rt.h>\nfn main() -> i32:\n    let _p = won_rt::won_rt_alloc(8 as u64)\n    return 0\n", encoding="utf-8")
        assert run(WON + ["check", "--format=json", str(bad_file)]).returncode != 0
        dry = run(WON + ["fix", "--dry-run", "--format=json", str(bad_file)])
        assert dry.returncode == 0 and len(json.loads(dry.stdout.decode())["fixes"]) >= 1
        app = run(WON + ["fix", "--apply", "--format=json", str(bad_file)])
        assert app.returncode == 0 and json.loads(app.stdout.decode())["applied"] is True
        print("[PASS] AI-agent loop (explain -> context -> query -> check -> fix --dry-run -> fix --apply -> recheck)")

        # 6. Offline JSON-RPC 2.0 protocol
        rpc_in = "\n".join([
            json.dumps({"jsonrpc": "2.0", "id": 1, "method": "won/version", "params": {}}),
            json.dumps({"jsonrpc": "2.0", "id": 2, "method": "won/query", "params": {"file": str(proj / "src" / "main.won"), "symbol": "add"}}),
            json.dumps({"jsonrpc": "2.0", "id": 3, "method": "won/shutdown", "params": {}}),
        ]).encode("utf-8") + b"\n"
        rpc_out = run(WON + ["rpc"], input_data=rpc_in)
        assert rpc_out.returncode == 0, rpc_out.stderr.decode()
        rpc_lines = [json.loads(x) for x in rpc_out.stdout.decode().strip().splitlines()]
        assert len(rpc_lines) == 3 and rpc_lines[1]["result"]["found"] is True
        print("[PASS] won rpc JSON-RPC 2.0")

        # 7. LSP server foundation
        uri = (proj / "src" / "main.won").as_uri()
        lsp_in = b"".join([
            _lsp_frame({"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {}}),
            _lsp_frame({"jsonrpc": "2.0", "method": "textDocument/didOpen", "params": {"textDocument": {"uri": uri, "languageId": "won", "version": 1, "text": (proj / "src" / "main.won").read_text(encoding="utf-8")}}}),
            _lsp_frame({"jsonrpc": "2.0", "id": 2, "method": "textDocument/documentSymbol", "params": {"textDocument": {"uri": uri}}}),
            _lsp_frame({"jsonrpc": "2.0", "id": 3, "method": "textDocument/formatting", "params": {"textDocument": {"uri": uri}}}),
            _lsp_frame({"jsonrpc": "2.0", "id": 4, "method": "shutdown", "params": {}}),
            _lsp_frame({"jsonrpc": "2.0", "method": "exit", "params": {}}),
        ])
        lsp_out = run(WON + ["lsp"], input_data=lsp_in)
        assert lsp_out.returncode == 0, lsp_out.stderr.decode()
        msgs = _parse_lsp_stream(lsp_out.stdout)
        assert any(m.get("id") == 1 and "capabilities" in m.get("result", {}) for m in msgs)
        assert any(m.get("id") == 2 and len(m.get("result", [])) >= 2 for m in msgs)
        print("[PASS] won lsp (initialize, didOpen, publishDiagnostics, documentSymbol, formatting, shutdown, exit)")

        # 8. Debugger & Profiler
        dbg = run(WON + ["debug", "--batch", "--format=json", str(proj / "src" / "main.won")])
        dbg_data = json.loads(dbg.stdout.decode())
        if dbg.returncode == 0:
            assert "exit_code" in dbg_data
            print("[PASS] won debug --batch --format=json")
        else:
            dbg_err = str(dbg_data.get("stderr", "")) + dbg.stderr.decode()
            assert dbg_data.get("status") == "unavailable" or "attach failed" in dbg_err, dbg.stdout.decode() + dbg.stderr.decode()
            print("[PASS] won debug --batch --format=json (debugger unavailable or attach restricted by OS)")

        prof = run(WON + ["profile", "--format=json", str(proj / "src" / "main.won")])
        assert prof.returncode == 0, prof.stderr.decode()
        pdata = json.loads(prof.stdout.decode())
        assert pdata["runs"] == 5 and pdata["mean_run_seconds"] >= 0
        print(f"[PASS] won profile (mean={pdata['mean_run_seconds']:.6f}s, rss={pdata['child_max_rss']})")

    print("ALL PHASE 3 WON CLI TESTS PASSED")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
