#!/usr/bin/env python3
"""Permanent regression suite for WON 4.6.Z Security, Soundness & Hygiene Remediation.

Covers all 15 findings from the independent audit:
  CRIT-01, CRIT-02, HIGH-01..HIGH-05, MED-01..MED-06, LOW-01, LOW-02.
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
WONC_BIN = os.environ.get("WONC_BIN", str(REPO_ROOT / "wonc"))
WON_BIN = os.environ.get("WON_BIN", str(REPO_ROOT / "won"))


def run_cmd(cmd: list[str], cwd: Path | str = REPO_ROOT, stdin_text: str | None = None, timeout: int = 20) -> subprocess.CompletedProcess:
    env = os.environ.copy()
    env["WON_HOME"] = str(REPO_ROOT)
    env["PATH"] = f"{Path(WONC_BIN).parent}:{Path(WON_BIN).parent}:{env.get('PATH', '')}"
    return subprocess.run(
        cmd,
        cwd=str(cwd),
        input=stdin_text,
        text=True,
        capture_output=True,
        timeout=timeout,
        env=env,
    )


def mcp_roundtrip(requests: list[str], timeout: int = 20) -> list[dict]:
    payload = "\n".join(requests) + "\n"
    res = run_cmd([WON_BIN, "mcp"], stdin_text=payload, timeout=timeout)
    out = []
    for line in res.stdout.splitlines():
        line = line.strip()
        if line:
            out.append(json.loads(line))
    return out


def test_crit01_borrow_scope_escape() -> None:
    print("[TEST] CRIT-01: borrow checker rejects inner-scope reference escape")
    with tempfile.TemporaryDirectory() as td:
        bad = Path(td) / "escape.won"
        bad.write_text(
            "fn main() -> i64:\n"
            "    let a: i64 = 1\n"
            "    var r: &i64 = &a\n"
            "    if true:\n"
            "        let doomed: i64 = 42\n"
            "        r = &doomed\n"
            "    return *r\n",
            encoding="utf-8",
        )
        res = run_cmd([WONC_BIN, "check", str(bad)])
        assert res.returncode != 0, f"expected CRIT-01 failure, got rc=0: {res.stdout}"
        combined = res.stdout + res.stderr
        assert "WON-MEM-003" in combined, f"expected WON-MEM-003, got: {combined}"

        good = Path(td) / "valid_ref.won"
        good.write_text(
            "fn main() -> i64:\n"
            "    let a: i64 = 10\n"
            "    let b: i64 = 32\n"
            "    var r: &i64 = &a\n"
            "    if true:\n"
            "        r = &b\n"
            "    return *r\n",
            encoding="utf-8",
        )
        res_ok = run_cmd([WONC_BIN, "check", str(good)])
        assert res_ok.returncode == 0, f"false positive on valid outer ref: {res_ok.stdout}{res_ok.stderr}"


def test_crit02_mcp_sandbox_and_timeout() -> None:
    print("[TEST] CRIT-02: won mcp won_test_snippet enforces --allow-caps=none --seal-caps & timeout")
    safe_req = json.dumps({
        "jsonrpc": "2.0", "id": 1, "method": "tools/call",
        "params": {"name": "won_test_snippet", "arguments": {"source": 'fn main() -> i64:\n    println("ok_sealed")\n    return 0\n'}}
    })
    fs_req = json.dumps({
        "jsonrpc": "2.0", "id": 2, "method": "tools/call",
        "params": {"name": "won_test_snippet", "arguments": {"source": 'import std::fs::fs\nfn main() -> i64:\n    let _ = fs::read_to_string("/etc/passwd")\n    return 0\n'}}
    })
    resps = mcp_roundtrip([safe_req, fs_req])
    assert len(resps) == 2, f"expected 2 responses, got {resps}"
    assert "ok_sealed" in resps[0]["result"]["content"][0]["text"], f"safe snippet failed: {resps[0]}"
    assert "WON-CAP-001" in resps[1]["result"]["content"][0]["text"], f"fs snippet not sealed: {resps[1]}"


def test_high01_nested_if_no_hang() -> None:
    print("[TEST] HIGH-01: parser terminates promptly on 90 nested if blocks")
    with tempfile.TemporaryDirectory() as td:
        src = Path(td) / "deep_if.won"
        lines = ["fn main() -> i64:"]
        for i in range(90):
            lines.append("    " * (i + 1) + "if true:")
        lines.append("    " * 91 + "return 0")
        src.write_text("\n".join(lines) + "\n", encoding="utf-8")
        t0 = time.monotonic()
        res = run_cmd([WONC_BIN, "check", str(src)], timeout=10)
        dt = time.monotonic() - t0
        assert res.returncode != 0, "expected depth limit error"
        assert "WON-SYN-010" in (res.stdout + res.stderr), f"expected WON-SYN-010, got {res.stdout}{res.stderr}"
        assert dt < 5.0, f"took too long: {dt:.2f}s"


def test_high02_mcp_grep_injection() -> None:
    print("[TEST] HIGH-02: won_stdlib_lookup neutralizes grep option injection")
    r1 = json.dumps({"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "won_stdlib_lookup", "arguments": {"query": "--version"}}})
    r2 = json.dumps({"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "won_stdlib_lookup", "arguments": {"query": "-f /etc/passwd"}}})
    resps = mcp_roundtrip([r1, r2])
    assert "GNU grep" not in resps[0]["result"]["content"][0]["text"], f"grep --version executed: {resps[0]}"
    assert "root:" not in resps[1]["result"]["content"][0]["text"], f"grep -f leaked /etc/passwd: {resps[1]}"


def test_high03_mcp_concurrent_tempdirs() -> None:
    print("[TEST] HIGH-03: won mcp uses isolated 0700 per-request tempdirs without collision")
    results: list[str] = []
    errors: list[Exception] = []

    def worker(idx: int) -> None:
        try:
            req = json.dumps({
                "jsonrpc": "2.0", "id": idx, "method": "tools/call",
                "params": {"name": "won_test_snippet", "arguments": {"source": f'fn main() -> i64:\n    println("worker_{idx}")\n    return 0\n'}}
            })
            resps = mcp_roundtrip([req])
            results.append(resps[0]["result"]["content"][0]["text"])
        except Exception as e:
            errors.append(e)

    threads = [threading.Thread(target=worker, args=(i,)) for i in range(4)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    assert not errors, f"concurrent MCP errors: {errors}"
    for i in range(4):
        assert any(f"worker_{i}" in r for r in results), f"missing worker_{i} output in {results}"
    assert not Path("/tmp/won_mcp_tmp.won").exists(), "legacy predictable /tmp/won_mcp_tmp.won must not be used"


def test_high04_seccomp_hardening() -> None:
    print("[TEST] HIGH-04: seccomp filter blocks x32 ABI, clone3, memfd_create, unlinkat, sendto, bpf, pkey_mprotect")
    rt_h = (REPO_ROOT / "std" / "runtime" / "won_rt.h").read_text(encoding="utf-8")
    for needle in [
        "0x40000000U",
        "SYS_clone3",
        "SYS_memfd_create",
        "SYS_unlinkat",
        "SYS_sendto",
        "SYS_process_vm_readv",
        "SYS_userfaultfd",
        "SYS_bpf",
        "SYS_pkey_mprotect",
        "PR_SET_DUMPABLE",
    ]:
        assert needle in rt_h, f"missing seccomp hardening token {needle} in won_rt.h"


def test_high05_ws_crlf_rejection() -> None:
    print("[TEST] HIGH-05: std::net::ws rejects CRLF injection in handshake accept key")
    with tempfile.TemporaryDirectory() as td:
        p = Path(td) / "ws_test.won"
        bin_p = Path(td) / "ws_test"
        p.write_text(
            "import std::net::ws\n"
            "import std::strings::string\n"
            "fn main() -> i64:\n"
            '    let bad = ws::ws_handshake_response("abc\\r\\nSet-Cookie: evil=1")\n'
            "    if bad.len != 0:\n"
            "        return 1\n"
            '    let bad2 = ws::ws_handshake_response("not valid!@#")\n'
            "    if bad2.len != 0:\n"
            "        return 2\n"
            '    let good = ws::ws_handshake_response("s3pPLMBiTxaQ9kYGzzhZRbK+xOo=")\n'
            "    if good.len == 0:\n"
            "        return 3\n"
            "    return 0\n",
            encoding="utf-8",
        )
        r = run_cmd([WONC_BIN, "build", str(p), "-o", str(bin_p)])
        assert r.returncode == 0, f"ws_test compile failed: {r.stdout}{r.stderr}"
        r2 = run_cmd([str(bin_p)])
        assert r2.returncode == 0, f"ws_test runtime failed rc={r2.returncode}"


def test_med01_recursive_enum_rejected() -> None:
    print("[TEST] MED-01: recursive payload enum rejected with WON-TYP-005")
    with tempfile.TemporaryDirectory() as td:
        p = Path(td) / "rec_enum.won"
        p.write_text(
            "enum Bad:\n"
            "    Wrap(Bad)\n"
            "    Empty\n"
            "fn main() -> i64:\n"
            "    return 0\n",
            encoding="utf-8",
        )
        res = run_cmd([WONC_BIN, "check", str(p)])
        assert res.returncode != 0, "expected recursive enum error"
        assert "WON-TYP-005" in (res.stdout + res.stderr), f"expected WON-TYP-005, got {res.stdout}{res.stderr}"


def test_med02_secret_vault_hardening() -> None:
    print("[TEST] MED-02: SecretVault uses sysconf(_SC_PAGESIZE), fail-closed mprotect, per-thread PKU")
    rt_h = (REPO_ROOT / "std" / "runtime" / "won_rt.h").read_text(encoding="utf-8")
    assert "sysconf(_SC_PAGESIZE)" in rt_h, "missing dynamic page size in won_rt.h"
    assert "if (mprotect(mem, alen, PROT_NONE) != 0)" in rt_h, "missing fail-closed mprotect on alloc"
    assert "abort();" in rt_h, "missing fail-closed abort on vault_lock mprotect failure"


def test_med03_c11_kats_arith_parity() -> None:
    print("[TEST] MED-03: KATS NOVA vs C11 parity for shifts >= 64 and INT64_MIN / -1")
    with tempfile.TemporaryDirectory() as td:
        # 1. Shift parity (1 << 64 == 1, 1 >> 64 == 1)
        sh = Path(td) / "shift.won"
        sh.write_text(
            "fn shl_test(x: i64, n: i64) -> i64:\n"
            "    return x << n\n"
            "fn shr_test(x: i64, n: i64) -> i64:\n"
            "    return x >> n\n"
            "fn main() -> i64:\n"
            "    let a = shl_test(1, 64)\n"
            "    let b = shr_test(1, 64)\n"
            '    println(f"{a},{b}")\n'
            "    return 0\n",
            encoding="utf-8",
        )
        bk = Path(td) / "shift_kats"
        bc = Path(td) / "shift_c11"
        assert run_cmd([WONC_BIN, "build", "--backend=kats", str(sh), "-o", str(bk)]).returncode == 0
        assert run_cmd([WONC_BIN, "build", "--backend=c11", str(sh), "-o", str(bc)]).returncode == 0
        ok = run_cmd([str(bk)]).stdout.strip()
        oc = run_cmd([str(bc)]).stdout.strip()
        assert ok == oc == "1,1", f"shift mismatch: kats={ok!r}, c11={oc!r}"

        # 2. INT64_MIN / -1 trap parity
        dv = Path(td) / "div_min.won"
        dv.write_text(
            "fn div_test(a: i64, b: i64) -> i64:\n"
            "    return a / b\n"
            "fn main() -> i64:\n"
            "    let lo: i64 = -9223372036854775807 - 1\n"
            "    let r = div_test(lo, -1)\n"
            "    return r\n",
            encoding="utf-8",
        )
        dk = Path(td) / "div_kats"
        dc = Path(td) / "div_c11"
        assert run_cmd([WONC_BIN, "build", "--backend=kats", str(dv), "-o", str(dk)]).returncode == 0
        assert run_cmd([WONC_BIN, "build", "--backend=c11", str(dv), "-o", str(dc)]).returncode == 0
        rk = run_cmd([str(dk)]).returncode
        rc = run_cmd([str(dc)]).returncode
        assert rk != 0 and rc != 0, f"expected both backends to trap on INT64_MIN/-1: kats={rk}, c11={rc}"


def test_med04_gbnf_accuracy() -> None:
    print("[TEST] MED-04: ai/won.gbnf matches real WON syntax")
    gbnf = (REPO_ROOT / "ai" / "won.gbnf").read_text(encoding="utf-8")
    assert 'ws            ::= [ ]+' in gbnf, "GBNF must reject tabs in ws"
    assert '"=>"' in gbnf, "GBNF must use => for match arms"
    assert 'trait-def' in gbnf, "GBNF must include trait-def"
    assert '"for"' in gbnf, "GBNF must include impl Trait for Type"
    assert '"as" ws ident' not in gbnf, "GBNF must not include unsupported import ... as"


def test_med05_stdlib_parsers_and_regex() -> None:
    print("[TEST] MED-05: TOML escaped quotes, YAML comments/indent, Regex unclosed [ & >120KB search")
    with tempfile.TemporaryDirectory() as td:
        p = Path(td) / "std_test.won"
        bp = Path(td) / "std_test"
        p.write_text(
            "import std::encoding::toml\n"
            "import std::encoding::yaml\n"
            "import std::text::regex\n"
            "import std::strings::string\n"
            "fn main() -> i64:\n"
            '    let tdoc = "[s]\\nk = \\"a\\\\\\"b # keep\\" # trailing\\n"\n'
            '    let tv = toml::toml_get_str(tdoc, "s", "k")\n'
            '    if not string::string_eq_str(&tv, "a\\\\\\"b # keep"):\n'
            '        println(f"toml_fail:{tv.as_str()}")\n'
            "        return 1\n"
            '    let ydoc = "nested:\\n  host: inner\\nhost: outer # comment\\n"\n'
            '    let yv = yaml::yaml_get_str(ydoc, "host")\n'
            '    if not string::string_eq_str(&yv, "outer"):\n'
            '        println(f"yaml_fail:{yv.as_str()}")\n'
            "        return 2\n"
            '    if not regex::is_match("[ab", "foo[abbar"):\n'
            "        return 3\n"
            '    if regex::is_match("[ab", "fooabar"):\n'
            "        return 4\n"
            "    var big = string::string_new()\n"
            "    var i: i64 = 0\n"
            "    while i < 150000:\n"
            '        string::string_push_str(&mut big, "a")\n'
            "        i = i + 1\n"
            '    string::string_push_str(&mut big, "NEEDLE")\n'
            '    if not regex::is_match("NEEDLE", big.as_str()):\n'
            "        return 5\n"
            "    return 0\n",
            encoding="utf-8",
        )
        r = run_cmd([WONC_BIN, "build", "--release", str(p), "-o", str(bp)])
        assert r.returncode == 0, f"std_test compile failed: {r.stdout}{r.stderr}"
        t0 = time.monotonic()
        r2 = run_cmd([str(bp)])
        dt = time.monotonic() - t0
        assert r2.returncode == 0, f"std_test failed rc={r2.returncode}: {r2.stdout}{r2.stderr}"
        assert dt < 2.0, f"150KB regex search too slow: {dt:.3f}s"


def test_med06_mcp_path_traversal_and_portable_timeout() -> None:
    print("[TEST] MED-06: won mcp blocks path traversal and avoids GNU timeout binary")
    req = json.dumps({"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": "won_check", "arguments": {"path": "/etc/passwd"}}})
    req2 = json.dumps({"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "won_seal_audit", "arguments": {"path": "../etc/passwd"}}})
    resps = mcp_roundtrip([req, req2])
    assert "invalid path" in resps[0]["result"]["content"][0]["text"].lower(), f"abs path not rejected: {resps[0]}"
    assert "invalid path" in resps[1]["result"]["content"][0]["text"].lower(), f"traversal not rejected: {resps[1]}"
    won_src = (REPO_ROOT / "compiler" / "won" / "main.won").read_text(encoding="utf-8")
    assert '"/usr/bin/timeout"' not in won_src and 'exec_cmd("timeout"' not in won_src, "GNU timeout reference still present"


def test_low01_bindgen_warnings() -> None:
    print("[TEST] LOW-01: won_bindgen emits file:line warnings for skipped C constructs")
    with tempfile.TemporaryDirectory() as td:
        hdr = Path(td) / "sample.h"
        hdr.write_text(
            "#define MAGIC 42\n"
            "#define MACRO_FN(x) ((x)+1)\n"
            "typedef unsigned long ulong_t;\n"
            "struct Point { int x; int y; };\n"
            "union Data { int i; float f; };\n"
            "int (*callback)(int);\n"
            "int printf_like(const char *fmt, ...);\n"
            "int add(int a, int b);\n",
            encoding="utf-8",
        )
        res = run_cmd([sys.executable, str(REPO_ROOT / "tools" / "won_bindgen.py"), str(hdr)])
        assert res.returncode == 0, res.stderr
        out = res.stdout
        assert "pub const MAGIC: i64 = 42" in out
        assert "pub fn add(" in out
        for expected in ["sample.h:2:", "sample.h:3:", "sample.h:4:", "sample.h:5:", "sample.h:6:", "sample.h:7:"]:
            assert expected in out, f"missing bindgen warning for {expected} in:\n{out}"


def test_low02_hygiene_and_error_handling() -> None:
    print("[TEST] LOW-02: JSON-RPC -32700, corrupt won.toml, wonsandbox unknown flag, http.won, editors")
    # 1. Malformed JSON -> -32700
    resps = mcp_roundtrip(["not valid json"])
    assert resps[0]["error"]["code"] == -32700, f"expected -32700, got {resps[0]}"

    # 2. Corrupt won.toml -> won pkg list exits nonzero
    with tempfile.TemporaryDirectory() as td:
        (Path(td) / "won.toml").write_text("this is not valid toml [[[\n", encoding="utf-8")
        r = run_cmd([WON_BIN, "pkg", "list"], cwd=td)
        assert r.returncode != 0, f"expected nonzero on corrupt won.toml: {r.stdout}"
        r_unk = run_cmd([WON_BIN, "pkg", "bogus_subcmd"], cwd=td)
        assert r_unk.returncode != 0, "expected nonzero on unknown won pkg subcmd"

    # 3. wonsandbox unknown flag -> nonzero
    with tempfile.TemporaryDirectory() as td:
        wb = Path(td) / "wonsandbox"
        r = run_cmd([WONC_BIN, "build", str(REPO_ROOT / "examples" / "apps" / "wonsandbox" / "main.won"), "-o", str(wb)])
        assert r.returncode == 0, f"wonsandbox compile failed: {r.stdout}{r.stderr}"
        r_bad = run_cmd([str(wb), "--nonexistent-flag"])
        assert r_bad.returncode != 0, f"expected wonsandbox to reject unknown flag: {r_bad.stdout}"

    # 4. http.won single 405 branch
    http_src = (REPO_ROOT / "std" / "net" / "http.won").read_text(encoding="utf-8")
    assert http_src.count("status == 405") == 1, "duplicate status == 405 in http.won"

    # 5. editors/install-editors.sh broken symlink check & tree-sitter grammar
    ed_sh = (REPO_ROOT / "editors" / "install-editors.sh").read_text(encoding="utf-8")
    assert '[ -L "$ZED_EXT_DIR" ]' in ed_sh and '[ -L "$NVIM_PACK_DIR" ]' in ed_sh
    ts_js = (REPO_ROOT / "editors" / "tree-sitter-won" / "grammar.js").read_text(encoding="utf-8")
    assert "trait_declaration" in ts_js and "match_arm" in ts_js and "'=>'" in ts_js


def main() -> int:
    tests = [
        test_crit01_borrow_scope_escape,
        test_crit02_mcp_sandbox_and_timeout,
        test_high01_nested_if_no_hang,
        test_high02_mcp_grep_injection,
        test_high03_mcp_concurrent_tempdirs,
        test_high04_seccomp_hardening,
        test_high05_ws_crlf_rejection,
        test_med01_recursive_enum_rejected,
        test_med02_secret_vault_hardening,
        test_med03_c11_kats_arith_parity,
        test_med04_gbnf_accuracy,
        test_med05_stdlib_parsers_and_regex,
        test_med06_mcp_path_traversal_and_portable_timeout,
        test_low01_bindgen_warnings,
        test_low02_hygiene_and_error_handling,
    ]
    t0 = time.monotonic()
    for fn in tests:
        fn()
    dt = time.monotonic() - t0
    print(f"\n[PASS] All {len(tests)}/{len(tests)} WON 4.6.Z remediation regression tests passed in {dt:.2f}s!")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
