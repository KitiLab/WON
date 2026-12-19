#!/usr/bin/env python3
"""v1.4  `won` CLI Python/Go  `won query`AI  AI Guide """

from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def make_python_free_env(wonc_bin: Path, clean_bin_dir: Path) -> dict[str, str]:
    """ python/python3/go  PATH `won`  Python/Go """
    clean_bin_dir.mkdir(parents=True, exist_ok=True)
    for tool in ("cc", "clang", "gcc", "ld", "as", "ar", "sh", "env"):
        found = shutil.which(tool)
        if found:
            dst = clean_bin_dir / tool
            if not dst.exists():
                os.symlink(found, dst)
    env = os.environ.copy()
    env["PATH"] = str(clean_bin_dir)
    env["WONC_BIN"] = str(wonc_bin)
    return env


def run_won(won_bin: Path, args: list[str], env: dict[str, str], cwd: Path, stdin_data: str | None = None) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        [str(won_bin), *args],
        cwd=str(cwd),
        env=env,
        input=stdin_data,
        capture_output=True,
        text=True,
    )


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify v1.4 native won CLI, live query, AI repair, RPC/LSP, and AI Guide")
    ap.add_argument("--wonc", required=True, help="Path to wonc compiler binary")
    args = ap.parse_args()

    wonc_bin = Path(args.wonc).resolve()
    with tempfile.TemporaryDirectory(prefix="won_v14_cli_") as td:
        tdir = Path(td)
        won_bin = tdir / "won"
        rb = subprocess.run(
            [str(wonc_bin), "build", "--release", "-o", str(won_bin), str(ROOT / "compiler" / "won" / "main.won")],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        assert rb.returncode == 0, f"failed to build native won CLI: {rb.stdout}\n{rb.stderr}"
        assert won_bin.exists() and won_bin.stat().st_size > 0

        env = make_python_free_env(wonc_bin, tdir / "clean_bin")

        r_ver = run_won(won_bin, ["version", "--format=json"], env, ROOT)
        assert r_ver.returncode == 0, r_ver.stdout + r_ver.stderr
        ver = json.loads(r_ver.stdout)
        assert ver["schema_version"] == "won.cli/v1"
        assert ver["won_version"] in ("1.4.0-native", "2.0.0-native", "2.6.0-native", "4.0.0-aether", "4.0.1-aether", "4.0.2-aether", "4.0.3-aether", "4.1.0-aether", "4.2.0-aether", "4.3.0-aether", "4.4.0-nova", "4.4.1-nova", "4.4.2-nova", "4.5.0-nova", "4.5.1-nova", "4.6.0-nova", "4.6.C-nova", "4.6.Z-nova", "4.7.0", (Path(__file__).resolve().parents[1] / "VERSION").read_text(encoding="utf-8").strip())
        assert ver["python_dependency"] is False and ver["go_dependency"] is False

        r_doc = run_won(won_bin, ["doctor", "--format=json"], env, ROOT)
        assert r_doc.returncode == 0, r_doc.stdout + r_doc.stderr
        doc = json.loads(r_doc.stdout)
        assert doc["status"] == "ok" and doc["wonc_ok"] is True and doc["cc_ok"] is True

        # 3. new + check + run + fmt + agent-rules + profile
        proj = tdir / "demo_app"
        r_new = run_won(won_bin, ["new", str(proj), "--template=testable", "--format=json"], env, ROOT)
        assert r_new.returncode == 0, r_new.stdout + r_new.stderr
        assert (proj / "won.toml").is_file() and (proj / "src" / "main.won").is_file() and (proj / "AGENTS.md").is_file()

        main_won = proj / "src" / "main.won"
        assert run_won(won_bin, ["check", str(main_won)], env, ROOT).returncode == 0
        r_run = run_won(won_bin, ["run", str(main_won)], env, ROOT)
        assert r_run.returncode == 0 and "ok" in r_run.stdout, (
            f"won run failed: rc={r_run.returncode} stdout={r_run.stdout!r} stderr={r_run.stderr!r}"
        )
        assert run_won(won_bin, ["fmt", "--check", str(main_won)], env, ROOT).returncode == 0
        assert run_won(won_bin, ["agent-rules", "--check", str(proj)], env, ROOT).returncode == 0

        r_prof = run_won(won_bin, ["profile", str(main_won), "--format=json"], env, ROOT)
        assert r_prof.returncode == 0, r_prof.stdout + r_prof.stderr
        prof = json.loads(r_prof.stdout)
        assert prof["status"] == "ok" and prof["binary_bytes"] > 0

        r_insp = run_won(won_bin, ["inspect", str(main_won)], env, ROOT)
        assert r_insp.returncode == 0
        insp = json.loads(r_insp.stdout)
        syms = {s["name"]: s["line"] for s in insp["facts"]["symbols"]}
        assert syms.get("add") == 1 and syms.get("main") == 4, syms

        q_def = json.loads(run_won(won_bin, ["query", str(main_won), "--kind=symbol-def", "--name=add"], env, ROOT).stdout)
        assert q_def["found"] is True and q_def["definitions"][0]["line"] == 1

        q_type = json.loads(run_won(won_bin, ["query", str(main_won), "--kind=type-at", "--line=4"], env, ROOT).stdout)
        assert q_type["query_kind"] == "type-at"

        q_ref = json.loads(run_won(won_bin, ["query", str(main_won), "--kind=references", "--name=add"], env, ROOT).stdout)
        assert len(q_ref["references"]) >= 2

        q_cg = json.loads(run_won(won_bin, ["query", str(main_won), "--kind=call-graph"], env, ROOT).stdout)
        assert any(e["caller"] == "main" and e["callee"] == "add" for e in q_cg["edges"]), q_cg

        q_own = json.loads(run_won(won_bin, ["query", str(main_won), "--kind=ownership-state"], env, ROOT).stdout)
        assert q_own["drop_elaborated"] is True

        q_ffi = json.loads(run_won(won_bin, ["query", str(main_won), "--kind=ffi-contracts"], env, ROOT).stdout)
        assert q_ffi["unsafe_blocks"] == 0

        q_cap = json.loads(run_won(won_bin, ["query", str(main_won), "--kind=capabilities"], env, ROOT).stdout)
        assert q_cap["caps_mask"] == 0

        dbg_out = tdir / "dbg_bin"
        r_dbg = run_won(won_bin, ["build", "--debug", "--emit-c", "-o", str(dbg_out), str(main_won)], env, ROOT)
        assert r_dbg.returncode == 0
        dbg_c = Path(str(dbg_out) + ".won.c").read_text(encoding="utf-8")
        assert "#line 4 " in dbg_c

        bad_ffi = tdir / "bad_ffi.won"
        bad_ffi.write_text(
            "#import <won_rt.h>\n\nfn main() -> i64:\n    let ts = won_rt::won_rt_time_monotonic_ns()\n    if ts <= 0:\n        return 1\n    return 0\n",
            encoding="utf-8",
        )
        r_bad = run_won(won_bin, ["check", str(bad_ffi)], env, ROOT)
        assert r_bad.returncode != 0
        assert "WON-SEC-001" in r_bad.stdout and "^" in r_bad.stdout and "= hint:" in r_bad.stdout, r_bad.stdout

        r_dry = run_won(won_bin, ["fix", "--dry-run", "--format=json", str(bad_ffi)], env, ROOT)
        assert r_dry.returncode == 0, r_dry.stdout
        dry = json.loads(r_dry.stdout)
        assert dry["code"] == "WON-SEC-001" and dry["action"] == "wrap-ffi-call-in-unsafe" and dry["applied"] is False

        r_app = run_won(won_bin, ["fix", "--apply", "--format=json", str(bad_ffi)], env, ROOT)
        assert r_app.returncode == 0, r_app.stdout
        app = json.loads(r_app.stdout)
        assert app["applied"] is True and app["verified"] is True
        assert run_won(won_bin, ["run", str(bad_ffi)], env, ROOT).returncode == 0

        rpc_in = "\n".join([
            json.dumps({"jsonrpc": "2.0", "id": 1, "method": "won/version"}),
            json.dumps({"jsonrpc": "2.0", "id": 2, "method": "won/explain", "params": {"code": "WON-MEM-001"}}),
            json.dumps({"jsonrpc": "2.0", "id": 3, "method": "won/query", "params": {"file": str(main_won), "kind": "symbol-def", "name": "add"}}),
            json.dumps({"jsonrpc": "2.0", "id": 4, "method": "won/shutdown"}),
        ]) + "\n"
        r_rpc = run_won(won_bin, ["rpc"], env, ROOT, stdin_data=rpc_in)
        assert r_rpc.returncode == 0, r_rpc.stdout + r_rpc.stderr
        rpc_lines = [json.loads(line) for line in r_rpc.stdout.strip().splitlines()]
        assert len(rpc_lines) == 4
        assert rpc_lines[0]["result"]["won_version"] in ("1.4.0-native", "2.0.0-native", "2.6.0-native", "4.0.0-aether", "4.0.1-aether", "4.0.2-aether", "4.0.3-aether", "4.1.0-aether", "4.2.0-aether", "4.3.0-aether", "4.4.0-nova", "4.4.1-nova", "4.4.2-nova", "4.5.0-nova", "4.5.1-nova", "4.6.0-nova", "4.6.C-nova", "4.6.Z-nova", "4.7.0", (Path(__file__).resolve().parents[1] / "VERSION").read_text(encoding="utf-8").strip())
        assert rpc_lines[1]["result"]["code"] == "WON-MEM-001"
        assert rpc_lines[2]["result"]["found"] is True
        assert rpc_lines[3]["result"]["status"] == "shutdown"

        def lsp_frame(obj: dict) -> str:
            body = json.dumps(obj)
            return f"Content-Length: {len(body.encode('utf-8'))}\r\n\r\n{body}"

        lsp_in = (
            lsp_frame({"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {}})
            + lsp_frame({"jsonrpc": "2.0", "id": 2, "method": "textDocument/documentSymbol", "params": {}})
            + lsp_frame({"jsonrpc": "2.0", "id": 3, "method": "shutdown"})
            + lsp_frame({"jsonrpc": "2.0", "method": "exit"})
        )
        r_lsp = run_won(won_bin, ["lsp"], env, ROOT, stdin_data=lsp_in)
        assert r_lsp.returncode == 0, r_lsp.stdout + r_lsp.stderr
        assert "won-lsp-native" in r_lsp.stdout and '"id":3' in r_lsp.stdout

        r_guide = subprocess.run(
            [sys.executable, str(ROOT / "ai" / "guide" / "verify_ai_guide.py"), "--wonc", str(wonc_bin)],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        assert r_guide.returncode == 0, r_guide.stdout + r_guide.stderr

        print(f"[PASS] v1.4 native won CLI (zero Python/Go runtime, bin={won_bin.stat().st_size}B, 7 live query kinds, AI-repair, RPC, LSP, AI Guide)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
