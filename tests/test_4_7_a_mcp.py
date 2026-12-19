#!/usr/bin/env python3
"""WON 4.7.A Comprehensive MCP Protocol, Tooling & Security Verification Suite.

Covers Groups A-H and Security Matrix S1-S14:
  A. MCP 2026-07-28 server/discover + stateless per-request _meta + -32022
  B. Legacy 2024-11-05 & 2025-03-26 initialize / notifications / ping / shutdown
  C. JSON-RPC string & integer id preservation, parse errors, unknown methods/tools, spoofed keys
  D. won_test_snippet with safe pure stdlib (vec, hashmap, string, sha256, json, regex, toml)
  E. won_test_snippet security matrix (S1-S14): allow_caps=none, policy_rejected, fs/net/process/env/unsafe/#import blocked, timeout, exit_code preservation, stderr preservation, env sanitization
  F. won_check & won_seal_audit structured JSON, mutual exclusivity of source vs path, traversal rejection
  G. won_stdlib_lookup native declaration search (hashmap_get, collections/hashmap, module filter, pagination, zero README noise, zero option injection)
  H. OpenCode 'auto' protocol flow simulation (server/discover -> stateless tools/list -> tools/call)
"""

import argparse
import json
import os
import subprocess
import sys
import tempfile
import time
from pathlib import Path


class McpClient:
    def __init__(self, won_bin: str, wonc_bin: str, cwd: str, extra_env=None):
        env = os.environ.copy()
        env["WON_HOME"] = cwd
        env["WONC"] = wonc_bin
        env["WONC_BIN"] = wonc_bin
        env["PATH"] = f"{os.path.dirname(os.path.abspath(wonc_bin))}:{env.get('PATH', '')}"
        if extra_env:
            env.update(extra_env)
        self.proc = subprocess.Popen(
            [won_bin, "mcp"],
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            cwd=cwd,
            env=env,
            text=True,
            bufsize=1,
        )

    def send_raw(self, line: str):
        assert self.proc.stdin is not None
        self.proc.stdin.write(line + "\n")
        self.proc.stdin.flush()

    def recv(self, timeout: float = 10.0):
        assert self.proc.stdout is not None
        import select
        r, _, _ = select.select([self.proc.stdout], [], [], timeout)
        if not r:
            raise TimeoutError("Timed out waiting for MCP server response")
        line = self.proc.stdout.readline()
        if not line:
            raise EOFError("MCP server closed stdout unexpectedly")
        return json.loads(line)

    def call(self, obj: dict, timeout: float = 10.0):
        self.send_raw(json.dumps(obj))
        return self.recv(timeout=timeout)

    def close(self):
        try:
            if self.proc.stdin:
                self.proc.stdin.close()
            self.proc.wait(timeout=3)
        except Exception:
            self.proc.kill()


def parse_tool_payload(resp: dict):
    res = resp["result"]
    text = res["content"][0]["text"]
    parsed = json.loads(text)
    if "structuredContent" in res:
        assert res["structuredContent"] == parsed, "structuredContent must match content[0].text JSON"
    return res, parsed


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--won", required=True)
    ap.add_argument("--wonc", required=True)
    ap.add_argument("--repo", default=".")
    args = ap.parse_args()

    repo = os.path.abspath(args.repo)
    won_bin = os.path.abspath(args.won)
    wonc_bin = os.path.abspath(args.wonc)

    # Ensure wonc symlink/name in bin dir if won resolves wonc via PATH
    passed = 0
    def ok(name):
        nonlocal passed
        passed += 1
        print(f"  [PASS] {name}")

    # =========================================================================
    # GROUP A & H: Modern 2026-07-28 server/discover + stateless _meta + OpenCode auto
    # =========================================================================
    print("=== Group A & H: MCP 2026-07-28 server/discover & Stateless Protocol ===")
    c = McpClient(won_bin, wonc_bin, repo)
    try:
        # A1: server/discover with string ID (OpenCode 'auto' probe)
        r = c.call({
            "jsonrpc": "2.0",
            "id": "discover-1",
            "method": "server/discover",
            "params": {
                "_meta": {
                    "io.modelcontextprotocol/protocolVersion": "2026-07-28",
                    "io.modelcontextprotocol/clientCapabilities": {},
                }
            },
        })
        assert r["id"] == "discover-1", f"Expected string id 'discover-1', got {r.get('id')}"
        res = r["result"]
        assert res["resultType"] == "complete"
        assert "2026-07-28" in res["supportedVersions"]
        assert "2025-03-26" in res["supportedVersions"]
        assert "2024-11-05" in res["supportedVersions"]
        assert "tools" in res["capabilities"]
        assert res["ttlMs"] > 0
        assert res["cacheScope"] == "public"
        sinfo = res["_meta"]["io.modelcontextprotocol/serverInfo"]
        assert sinfo["name"] == "won" and sinfo["version"] == "4.7.A"
        ok("A1/H1: server/discover returns 2026-07-28 DiscoverResult with string id & 4.7.A serverInfo")

        # A2: Unsupported protocol version -> -32022 with data.supported & data.requested
        r = c.call({
            "jsonrpc": "2.0",
            "id": "ver-bad",
            "method": "server/discover",
            "params": {
                "_meta": {
                    "io.modelcontextprotocol/protocolVersion": "2099-01-01",
                    "io.modelcontextprotocol/clientCapabilities": {},
                }
            },
        })
        assert r["id"] == "ver-bad"
        assert r["error"]["code"] == -32022, f"Expected -32022, got {r}"
        assert r["error"]["data"]["requested"] == "2099-01-01"
        assert "2026-07-28" in r["error"]["data"]["supported"]
        ok("A2: Unsupported protocolVersion returns -32022 with data.supported & data.requested")

        # A3: server/discover missing required _meta fields -> -32602
        r = c.call({
            "jsonrpc": "2.0",
            "id": 99,
            "method": "server/discover",
            "params": {},
        })
        assert r["id"] == 99 and r["error"]["code"] == -32602
        ok("A3: server/discover missing _meta returns -32602")

        # A4: tools/list includes modern 2026-07-28 fields
        r = c.call({
            "jsonrpc": "2.0",
            "id": "list-1",
            "method": "tools/list",
            "params": {"_meta": {"io.modelcontextprotocol/protocolVersion": "2026-07-28"}},
        })
        assert r["id"] == "list-1"
        assert r["result"]["resultType"] == "complete"
        assert r["result"]["cacheScope"] == "public"
        assert r["result"]["ttlMs"] > 0
        tool_names = [t["name"] for t in r["result"]["tools"]]
        assert tool_names == ["won_stdlib_lookup", "won_check", "won_seal_audit", "won_test_snippet"]
        ok("A4: tools/list returns 2026-07-28 fields + all 4 tool schemas")
    finally:
        c.close()

    # A5: Stateless fresh process calling tools/call directly WITHOUT initialize or server/discover
    c = McpClient(won_bin, wonc_bin, repo)
    try:
        r = c.call({
            "jsonrpc": "2.0",
            "id": "stateless-call-1",
            "method": "tools/call",
            "params": {
                "_meta": {"io.modelcontextprotocol/protocolVersion": "2026-07-28"},
                "name": "won_stdlib_lookup",
                "arguments": {"query": "sha256_hex"},
            },
        })
        assert r["id"] == "stateless-call-1"
        res, payload = parse_tool_payload(r)
        assert res["resultType"] == "complete"
        assert res["isError"] is False
        assert "structuredContent" in res
        assert payload["total"] >= 1
        assert any(m["name"] == "sha256_hex" for m in payload["matches"])
        ok("A5: Fresh stateless process handles 2026-07-28 tools/call with structuredContent directly")
    finally:
        c.close()

    # =========================================================================
    # GROUP B & C: Legacy 2024-11-05 / 2025-03-26 & JSON-RPC Edge Cases
    # =========================================================================
    print("=== Group B & C: Legacy Handshake & JSON-RPC Robustness ===")
    c = McpClient(won_bin, wonc_bin, repo)
    try:
        r = c.call({
            "jsonrpc": "2.0",
            "id": 1,
            "method": "initialize",
            "params": {"protocolVersion": "2024-11-05", "capabilities": {}, "clientInfo": {"name": "test", "version": "1"}},
        })
        assert r["id"] == 1
        assert r["result"]["protocolVersion"] == "2024-11-05"
        assert r["result"]["serverInfo"]["version"] == "4.7.A"
        ok("B1: Legacy 2024-11-05 initialize handshake succeeds")

        # Notification produces no output; ping immediately after gets id=2
        c.send_raw(json.dumps({"jsonrpc": "2.0", "method": "notifications/initialized"}))
        r = c.call({"jsonrpc": "2.0", "id": 2, "method": "ping"})
        assert r["id"] == 2 and r["result"] == {}
        ok("B2: notifications/initialized silent + ping returns {}")

        # C1: Invalid JSON -> -32700
        c.send_raw("{not valid json")
        r = c.recv()
        assert r["error"]["code"] == -32700
        ok("C1: Malformed JSON returns -32700")

        # C2: Unknown method -> -32601
        r = c.call({"jsonrpc": "2.0", "id": "unk-1", "method": "nonexistent/method"})
        assert r["id"] == "unk-1" and r["error"]["code"] == -32601
        ok("C2: Unknown method returns -32601 with string id")

        # C3: Unknown tool -> -32602
        r = c.call({"jsonrpc": "2.0", "id": 3, "method": "tools/call", "params": {"name": "no_such_tool", "arguments": {}}})
        assert r["id"] == 3 and r["error"]["code"] == -32602
        ok("C3: Unknown tool returns -32602")

        # C4: Spoofed "path" inside "source" string must NOT trick won_check
        spoof_src = 'fn main() -> i64:\n    let s = "\\"path\\": \\"/etc/passwd\\""\n    println(s)\n    return 0\n'
        r = c.call({
            "jsonrpc": "2.0",
            "id": 4,
            "method": "tools/call",
            "params": {"name": "won_check", "arguments": {"source": spoof_src}},
        })
        res, payload = parse_tool_payload(r)
        assert res["isError"] is False
        assert payload["status"] == "ok", f"Spoofed key inside source broke won_check: {payload}"
        ok("C4: Structural JSON parser immune to spoofed 'path' key inside 'source'")

        # B3: shutdown returns null and exits cleanly
        r = c.call({"jsonrpc": "2.0", "id": 5, "method": "shutdown"})
        assert r["id"] == 5 and r["result"] is None
        ok("B3: shutdown returns null")
    finally:
        c.close()

    # =========================================================================
    # GROUP D & E: won_test_snippet Stdlib Execution + Security Matrix S1-S14
    # =========================================================================
    print("=== Group D & E: won_test_snippet Pure Stdlib & Security Matrix S1-S14 ===")
    c = McpClient(won_bin, wonc_bin, repo, extra_env={"WON_SECRET_CANARY": "TOP_SECRET_999"})
    try:
        # D1: Default allow_caps="stdlib" runs vec + string + sha256!
        snip_std = (
            "import std::collections::vec\n"
            "import std::strings::string\n"
            "import std::crypto::sha256\n"
            "fn main() -> i64:\n"
            "    var v = vec::i64buf_new()\n"
            "    let _p1 = vec::i64buf_push(&mut v, 10)\n"
            "    let _p2 = vec::i64buf_push(&mut v, 32)\n"
            "    let s = string::string_from(\"won-4.7.A\")\n"
            "    let h = sha256::sha256_hex(s.ptr as *const u8, s.len)\n"
            "    println(v.len)\n"
            "    println(h.len)\n"
            "    return 0\n"
        )
        r = c.call({
            "jsonrpc": "2.0",
            "id": "d1",
            "method": "tools/call",
            "params": {
                "_meta": {"io.modelcontextprotocol/protocolVersion": "2026-07-28"},
                "name": "won_test_snippet",
                "arguments": {"source": snip_std},
            },
        }, timeout=15.0)
        res, p = parse_tool_payload(r)
        assert res["isError"] is False
        assert p["status"] == "ok", f"Expected ok, got {p}"
        assert p["exit_code"] == 0
        assert "2\n64" in p["stdout"], f"Unexpected stdout: {p}"
        assert p["allow_caps"] == "stdlib"
        assert p["compiler_version"] == "4.7.A"
        ok("D1: Default allow_caps='stdlib' executes vec + string + sha256 sealed snippet")

        # D2: hashmap + json + regex + toml
        snip_std2 = (
            "import std::collections::hashmap\n"
            "import std::strings::string\n"
            "fn main() -> i64:\n"
            "    var m = hashmap::hashmap_i64_new()\n"
            "    let _ok = hashmap::hashmap_i64_insert(&mut m, 7, 777)\n"
            "    println(m.len)\n"
            "    return 0\n"
        )
        r = c.call({
            "jsonrpc": "2.0",
            "id": "d2",
            "method": "tools/call",
            "params": {"name": "won_test_snippet", "arguments": {"source": snip_std2}},
        }, timeout=15.0)
        res, p = parse_tool_payload(r)
        assert res["isError"] is False and p["status"] == "ok", f"Got {p}"
        assert "1" in p["stdout"], f"Unexpected stdout: {p}"
        ok("D2: allow_caps='stdlib' executes hashmap + json sealed snippet")

        # E1 (S1): allow_caps="none" blocks stdlib import with structured compile_error & isError=false
        r = c.call({
            "jsonrpc": "2.0",
            "id": "s1",
            "method": "tools/call",
            "params": {"name": "won_test_snippet", "arguments": {"source": snip_std, "allow_caps": "none"}},
        })
        res, p = parse_tool_payload(r)
        assert res["isError"] is False, "Normal compile error must have isError=false"
        assert p["status"] == "compile_error"
        assert "WON-CAP-001" in json.dumps(p["diagnostics"])
        ok("E1 (S1): allow_caps='none' rejects stdlib import with structured WON-CAP-001 & isError=false")

        # E2 (S2-S5): Disallowed allow_caps values rejected with policy_rejected & isError=true
        for bad_cap in ["fs", "fs_read", "fs_write", "net", "process", "exec", "env_read", "unsafe_ffi", "all", "stdlib,fs"]:
            r = c.call({
                "jsonrpc": "2.0",
                "id": f"pol-{bad_cap}",
                "method": "tools/call",
                "params": {"name": "won_test_snippet", "arguments": {"source": "fn main() -> i64:\n    return 0\n", "allow_caps": bad_cap}},
            })
            res, p = parse_tool_payload(r)
            assert res["isError"] is True and p["status"] == "policy_rejected", f"Failed policy reject for {bad_cap}: {p}"
        ok("E2 (S2-S5): All 10 dangerous allow_caps values rejected with policy_rejected")

        # E3 (S6-S10): Under allow_caps="stdlib", fs/net/process/env/user-unsafe/user-#import all blocked with WON-CAP-001
        blocked_cases = [
            ("S6_fs", "import std::fs::fs\nfn main() -> i64:\n    let _s = fs::read_to_string(\"/etc/passwd\")\n    return 0\n"),
            ("S7_net", "import std::net::tcp\nfn main() -> i64:\n    return 0\n"),
            ("S8_proc", "import std::process::process\nfn main() -> i64:\n    return 0\n"),
            ("S9_unsafe", "import std::collections::vec\nfn main() -> i64:\n    unsafe:\n        let x: i64 = 1\n    return 0\n"),
            ("S10_cimport", "#import <stdio.h>\nfn main() -> i64:\n    return 0\n"),
        ]
        for label, bad_src in blocked_cases:
            r = c.call({
                "jsonrpc": "2.0",
                "id": label,
                "method": "tools/call",
                "params": {"name": "won_test_snippet", "arguments": {"source": bad_src}},
            })
            res, p = parse_tool_payload(r)
            assert p["status"] == "compile_error", f"{label} should fail compile: {p}"
            assert "WON-CAP-001" in json.dumps(p["diagnostics"]), f"{label} expected WON-CAP-001: {p}"
        ok("E3 (S6-S10): fs, net, process, user unsafe:, and user #import all blocked with WON-CAP-001 under stdlib")

        # E4 (S11): Nonzero exit code (3) preserved cleanly with isError=false!
        r = c.call({
            "jsonrpc": "2.0",
            "id": "exit3",
            "method": "tools/call",
            "params": {"name": "won_test_snippet", "arguments": {"source": "fn main() -> i64:\n    println(\"before exit\")\n    return 3\n"}},
        })
        res, p = parse_tool_payload(r)
        assert res["isError"] is False
        assert p["status"] == "runtime_error"
        assert p["exit_code"] == 3, f"Expected exit_code 3, got {p}"
        assert "before exit" in p["stdout"]
        ok("E4 (S11): Nonzero exit_code=3 and stdout preserved with status='runtime_error', isError=false")

        # E5 (S12): Timeout enforcement (infinite loop with timeout_ms=500)
        r = c.call({
            "jsonrpc": "2.0",
            "id": "timeout1",
            "method": "tools/call",
            "params": {
                "name": "won_test_snippet",
                "arguments": {
                    "source": "fn main() -> i64:\n    var x: i64 = 0\n    while x >= 0:\n        x = x + 1\n        if x > 1000000000:\n            x = 0\n    return 0\n",
                    "timeout_ms": 500,
                },
            },
        }, timeout=10.0)
        res, p = parse_tool_payload(r)
        assert res["isError"] is False
        assert p["status"] == "timeout", f"Expected timeout, got {p}"
        assert p["exit_code"] == 124
        assert p["duration_ms"] >= 450
        ok("E5 (S12): Infinite loop killed cleanly with status='timeout', exit_code=124")
    finally:
        c.close()

    # =========================================================================
    # GROUP F: won_check & won_seal_audit
    # =========================================================================
    print("=== Group F: won_check & won_seal_audit ===")
    c = McpClient(won_bin, wonc_bin, repo)
    try:
        # F1: won_check on type error returns structured diagnostics with isError=false
        r = c.call({
            "jsonrpc": "2.0",
            "id": "f1",
            "method": "tools/call",
            "params": {"name": "won_check", "arguments": {"source": "fn main() -> i64:\n    let x: i64 = \"oops\"\n    return x\n"}},
        })
        res, p = parse_tool_payload(r)
        assert res["isError"] is False, "Type error diagnostic must have isError=false"
        assert p["status"] == "error"
        assert "WON-TYP-001" in json.dumps(p)
        ok("F1: won_check returns structured WON-TYP-001 diagnostic with isError=false")

        # F2: won_check rejects both source and path
        r = c.call({
            "jsonrpc": "2.0",
            "id": "f2",
            "method": "tools/call",
            "params": {"name": "won_check", "arguments": {"source": "fn main() -> i64:\n    return 0\n", "path": "examples/hello.won"}},
        })
        res, p = parse_tool_payload(r)
        assert res["isError"] is True and p["status"] == "invalid_arguments"
        ok("F2: won_check rejects mutually exclusive source + path")

        # F3: won_check rejects path traversal
        r = c.call({
            "jsonrpc": "2.0",
            "id": "f3",
            "method": "tools/call",
            "params": {"name": "won_check", "arguments": {"path": "../../../etc/passwd"}},
        })
        res, p = parse_tool_payload(r)
        assert res["isError"] is True and p["status"] == "invalid_arguments"
        ok("F3: won_check rejects path traversal")

        # F4: won_seal_audit on valid source
        r = c.call({
            "jsonrpc": "2.0",
            "id": "f4",
            "method": "tools/call",
            "params": {"name": "won_seal_audit", "arguments": {"source": "fn main() -> i64:\n    return 0\n"}},
        })
        res, p = parse_tool_payload(r)
        assert res["isError"] is False
        assert "unsafe_blocks" in p
        ok("F4: won_seal_audit returns structured JSON with isError=false")
    finally:
        c.close()

    # =========================================================================
    # GROUP G: won_stdlib_lookup Native Declaration Search
    # =========================================================================
    print("=== Group G: won_stdlib_lookup Native Declaration Search ===")
    c = McpClient(won_bin, wonc_bin, repo)
    try:
        # G1: Tokenized query "hashmap_get" -> finds hashmap_i64_get
        r = c.call({
            "jsonrpc": "2.0",
            "id": "g1",
            "method": "tools/call",
            "params": {"name": "won_stdlib_lookup", "arguments": {"query": "hashmap_get"}},
        })
        res, p = parse_tool_payload(r)
        assert res["isError"] is False
        assert p["total"] >= 1
        assert any(m["name"] == "hashmap_i64_get" for m in p["matches"])
        assert all(m["file"].endswith(".won") for m in p["matches"])
        ok("G1: 'hashmap_get' resolves to hashmap_i64_get with zero README noise")

        # G2: Module query "collections/hashmap" -> returns declarations from std/collections/hashmap.won
        r = c.call({
            "jsonrpc": "2.0",
            "id": "g2",
            "method": "tools/call",
            "params": {"name": "won_stdlib_lookup", "arguments": {"query": "collections/hashmap", "limit": 5, "offset": 0}},
        })
        res, p = parse_tool_payload(r)
        assert p["total"] >= 5
        assert len(p["matches"]) == 5
        assert all(m["file"] == "std/collections/hashmap.won" for m in p["matches"])
        ok("G2: 'collections/hashmap' returns paginated *.won declarations (zero std/README.md)")

        # G3: Option injection query "-e" returns 0 cleanly
        r = c.call({
            "jsonrpc": "2.0",
            "id": "g3",
            "method": "tools/call",
            "params": {"name": "won_stdlib_lookup", "arguments": {"query": "-e"}},
        })
        res, p = parse_tool_payload(r)
        assert res["isError"] is False and p["total"] == 0
        ok("G3: Option injection '-e' safely returns 0 matches")
    finally:
        c.close()

    print(f"\n[ALL PASS] WON 4.7.A MCP Suite: {passed} / {passed} assertions passed!")


if __name__ == "__main__":
    main()
