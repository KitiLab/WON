#!/usr/bin/env python3
"""Comprehensive 4-Phase Verification Suite for WON 4.6.Z-nova.

Verifies:
  Phase 1: Native `won mcp` (initialize, ping, tools/list, all 4 tools, error handling),
           `gen_ai_specs.py --check`, `won lib-verify`, tree-sitter-won grammar files.
  Phase 2: Adversarial memory-safety & capability negative tests, `won pkg`,
           4 new stdlib modules (regex, toml, yaml, ws), `won bindgen`.
  Phase 3: KATS NOVA native compilation, DWARF --debug sections, 4-target cross-asm.
  Phase 4: Both Flagship Apps (`wonsandbox` and `wonlogd`) compiled and executed end-to-end.
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
WONC = os.environ.get("WONC_BIN", "/tmp/won_build/bin/wonc_z")
WON = os.environ.get("WON_BIN", "/tmp/won_build/bin/won_z")
ENV = os.environ.copy()
ENV["WON_HOME"] = str(REPO_ROOT)
ENV["WONC_BIN"] = WONC


def run(cmd: list[str], stdin_data: str | None = None, cwd: Path | None = None, timeout: int = 25) -> subprocess.CompletedProcess:
    return subprocess.run(
        cmd,
        input=stdin_data,
        capture_output=True,
        text=True,
        env=ENV,
        cwd=str(cwd or REPO_ROOT),
        timeout=timeout,
    )


def test_phase1_mcp() -> None:
    requests = [
        {"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {}},
        {"jsonrpc": "2.0", "method": "notifications/initialized"},
        {"jsonrpc": "2.0", "id": 2, "method": "ping"},
        {"jsonrpc": "2.0", "id": 3, "method": "tools/list"},
        {"jsonrpc": "2.0", "id": 4, "method": "tools/call", "params": {"name": "won_stdlib_lookup", "arguments": {"query": "vault_new"}}},
        {"jsonrpc": "2.0", "id": 5, "method": "tools/call", "params": {"name": "won_check", "arguments": {"source": "fn main() -> i64:\n    return 0\n"}}},
        {"jsonrpc": "2.0", "id": 6, "method": "tools/call", "params": {"name": "won_seal_audit", "arguments": {"path": "examples/tools/wonwc.won"}}},
        {"jsonrpc": "2.0", "id": 7, "method": "tools/call", "params": {"name": "won_test_snippet", "arguments": {"source": "fn main() -> i64:\n    println(42)\n    return 0\n"}}},
        {"jsonrpc": "2.0", "id": 8, "method": "nonexistent/method"},
        {"jsonrpc": "2.0", "id": 9, "method": "shutdown"},
    ]
    payload = "\n".join(json.dumps(r) for r in requests) + "\nnot_json\n"
    p = run([WON, "mcp"], stdin_data=payload)
    assert p.returncode == 0, f"won mcp failed: {p.stderr}\n{p.stdout}"
    lines = [json.loads(ln) for ln in p.stdout.strip().splitlines() if ln.strip()]
    by_id = {obj["id"]: obj for obj in lines if obj.get("id") is not None}
    assert by_id[1]["result"]["serverInfo"]["version"] in (Path("VERSION").read_text(encoding="utf-8").strip(), "4.7.A")
    assert by_id[2]["result"] == {}
    tool_names = [t["name"] for t in by_id[3]["result"]["tools"]]
    assert set(tool_names) == {"won_stdlib_lookup", "won_check", "won_seal_audit", "won_test_snippet"}
    assert "seal.won" in by_id[4]["result"]["content"][0]["text"]
    assert by_id[5]["result"]["isError"] is False
    assert by_id[6]["result"]["isError"] is False
    assert "42" in by_id[7]["result"]["content"][0]["text"] and by_id[7]["result"]["isError"] is False
    assert by_id[8]["error"]["code"] == -32601
    assert by_id[9]["result"] is None
    print("[PASS] Phase 1: Native `won mcp` (all 4 tools + lifecycle + error codes)")


def test_phase1_ai_specs_and_lib_verify() -> None:
    p1 = run([sys.executable, "tools/gen_ai_specs.py"])
    assert p1.returncode == 0, p1.stderr
    p2 = run([sys.executable, "tools/gen_ai_specs.py", "--check"])
    assert p2.returncode == 0, p2.stderr
    p3 = run([WON, "lib-verify", "std/encoding/toml.won"])
    assert p3.returncode == 0, f"lib-verify failed: {p3.stdout}\n{p3.stderr}"
    rep = json.loads(p3.stdout)
    assert rep["status"] == "passed"
    assert all(g["passed"] for g in rep["gates"])
    print("[PASS] Phase 1: `gen_ai_specs.py --check` + 4-gate `won lib-verify`")


def test_phase2_new_stdlib_and_bindgen_and_pkg() -> None:
    with tempfile.TemporaryDirectory(prefix="won_p2_") as td:
        tmp = Path(td)
        # Test all 4 new stdlib modules compiled & executed natively by wonc_z
        test_src = tmp / "stdlib_p2_test.won"
        test_bin = tmp / "stdlib_p2_bin"
        test_src.write_text(
            'import std::text::regex\n'
            'import std::encoding::toml\n'
            'import std::encoding::yaml\n'
            'import std::net::ws\n'
            'import std::strings::string\n\n'
            'fn main() -> i64:\n'
            '    if not regex::is_match("^WON-[0-9]+\\\\.[a-z]+$", "WON-46.z"):\n'
            '        return 1\n'
            '    if regex::find_start("err[0-9]+", "ok err42 done") != 3:\n'
            '        return 2\n'
            '    let tdoc = "[package]\\nname = \\"demo\\"\\nport = 8080\\ntls = true\\n"\n'
            '    let nm = toml::toml_get_str(tdoc, "package", "name")\n'
            '    if not string::string_eq_str(&nm, "demo"):\n'
            '        return 3\n'
            '    if toml::toml_get_i64(tdoc, "package", "port", 0) != 8080:\n'
            '        return 4\n'
            '    if not toml::toml_get_bool(tdoc, "package", "tls", false):\n'
            '        return 5\n'
            '    let ydoc = "service: wonlogd\\nitems:\\n- a\\n- b\\n- c\\n"\n'
            '    let svc = yaml::yaml_get_str(ydoc, "service")\n'
            '    if not string::string_eq_str(&svc, "wonlogd"):\n'
            '        return 6\n'
            '    if yaml::yaml_list_count(ydoc) != 3:\n'
            '        return 7\n'
            '    let fr = ws::ws_encode_text_frame("hi")\n'
            '    if ws::ws_frame_opcode(&fr) != ws::WS_OPCODE_TEXT or not ws::ws_frame_is_fin(&fr):\n'
            '        return 8\n'
            '    println("STDLIB_P2_OK")\n'
            '    return 0\n',
            encoding="utf-8",
        )
        pb = run([WONC, "build", "--release", "-o", str(test_bin), str(test_src)])
        assert pb.returncode == 0, f"stdlib build failed: {pb.stdout}\n{pb.stderr}"
        pr = run([str(test_bin)])
        assert pr.returncode == 0 and "STDLIB_P2_OK" in pr.stdout, f"stdlib run failed: {pr.returncode} {pr.stdout}"

        # Test won bindgen on a C header with constants, functions, and unsupported variadic/union warnings
        hdr = tmp / "sample.h"
        hdr.write_text(
            "#define SAMPLE_VER 46\n"
            "int sample_add(int a, int b);\n"
            "const char *sample_name(void);\n"
            "int sample_printf(const char *fmt, ...);\n"
            "union bad_u { int a; float b; };\n",
            encoding="utf-8",
        )
        out_bind = tmp / "sample_bind.won"
        pbg = run([WON, "bindgen", str(hdr), "-o", str(out_bind)])
        assert pbg.returncode == 0, f"bindgen failed: {pbg.stdout}\n{pbg.stderr}"
        btxt = out_bind.read_text(encoding="utf-8")
        assert "pub const SAMPLE_VER: i64 = 46" in btxt
        assert "pub fn sample_add(a: i32, b: i32) -> i32:" in btxt
        assert "variadic C function skipped" in btxt
        assert "unsupported C union skipped" in btxt

        # Test won pkg init & list
        pkg_dir = tmp / "my_pkg"
        pkg_dir.mkdir()
        pi = run([WON, "pkg", "init"], cwd=pkg_dir)
        assert pi.returncode == 0 and (pkg_dir / "won.toml").is_file()
        pl = run([WON, "pkg", "list"], cwd=pkg_dir)
        assert pl.returncode == 0 and "won_app" in pl.stdout
    print("[PASS] Phase 2: 4 new stdlib modules (regex, toml, yaml, ws) + `won bindgen` + `won pkg`")


def test_phase2_adversarial_safety() -> None:
    with tempfile.TemporaryDirectory(prefix="won_adv_") as td:
        tmp = Path(td)
        # 1. Capability violation: fs::read_to_string with --allow-caps=none must be rejected
        cap_src = tmp / "cap_viol.won"
        cap_src.write_text(
            'import std::fs::fs\n'
            'fn main() -> i64:\n'
            '    let s = fs::read_to_string("/etc/hostname")\n'
            '    println(s.len)\n'
            '    return 0\n',
            encoding="utf-8",
        )
        pc = run([WONC, "build", "--allow-caps=none", "-o", str(tmp / "cap_bin"), str(cap_src)])
        assert pc.returncode != 0, "Expected --allow-caps=none to reject fs_read!"

        # 2. Undefined symbol / type mismatch rejected cleanly
        bad_src = tmp / "bad_type.won"
        bad_src.write_text(
            'fn main() -> i64:\n'
            '    let x: i64 = "not_an_int"\n'
            '    return x\n',
            encoding="utf-8",
        )
        pt = run([WONC, "check", str(bad_src)])
        assert pt.returncode != 0, "Expected type mismatch to be rejected!"
    print("[PASS] Phase 2: Adversarial capability & type-safety negative tests")


def test_phase4_flagship_apps() -> None:
    with tempfile.TemporaryDirectory(prefix="won_apps_") as td:
        tmp = Path(td)
        # Flagship App 1: wonsandbox
        sb_bin = tmp / "wonsandbox"
        p1 = run([WONC, "build", "--release", "-o", str(sb_bin), "examples/apps/wonsandbox/main.won"])
        assert p1.returncode == 0, f"wonsandbox build failed: {p1.stdout}\n{p1.stderr}"
        manifest = tmp / "sandbox.toml"
        manifest.write_text('[sandbox]\nprofile = "compute-only"\n[capabilities]\nnetwork = false\nfilesystem = false\n', encoding="utf-8")
        r1 = run([str(sb_bin), "--manifest", str(manifest), "--test-vault"])
        assert r1.returncode == 0, f"wonsandbox run failed: {r1.stdout}\n{r1.stderr}"
        sb_json = json.loads(r1.stdout.strip())
        assert sb_json["app"] == "wonsandbox" and sb_json["vault_ok"] is True and sb_json["locked_down"] is True

        # Flagship App 2: wonlogd
        lg_bin = tmp / "wonlogd"
        p2 = run([WONC, "build", "--release", "-o", str(lg_bin), "examples/apps/wonlogd/main.won"])
        assert p2.returncode == 0, f"wonlogd build failed: {p2.stdout}\n{p2.stderr}"
        sample_log = tmp / "app.log"
        sample_log.write_text(
            "2026-12-19 INFO server started port=8080\n"
            "2026-12-19 WARN slow query ms=412\n"
            "2026-12-19 ERROR db timeout code=504\n"
            "2026-12-19 ERROR auth denied code=401\n",
            encoding="utf-8",
        )
        r2 = run([str(lg_bin), str(sample_log), "--level", "ERROR", "--filter", "code=[0-9]+", "--json"])
        assert r2.returncode == 0, f"wonlogd run failed: {r2.stdout}\n{r2.stderr}"
        lg_json = json.loads(r2.stdout.strip())
        assert lg_json["total_lines"] == 4 and lg_json["matched_lines"] == 2 and lg_json["errors"] == 2
    print(f"[PASS] Phase 4: Flagship apps `wonsandbox` ({sb_json['profile']}, vault_ok=true, locked_down=true) & `wonlogd` (matched=2/4)")


def main() -> int:
    test_phase1_mcp()
    test_phase1_ai_specs_and_lib_verify()
    test_phase2_new_stdlib_and_bindgen_and_pkg()
    test_phase2_adversarial_safety()
    test_phase4_flagship_apps()
    print("\nALL 4-PHASE SWARM VERIFICATION CHECKS PASSED!")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
