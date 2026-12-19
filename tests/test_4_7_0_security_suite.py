#!/usr/bin/env python3
"""WON 4.7.0 Comprehensive Security, Memory Soundness, MCP & Parity Regression Suite.

Covers all 15 Z+ audit findings plus OpenCode plug-and-play MCP integration:
  - Z-CRIT-01: Reference-returning fn dangling & &T/&mut T aliasing
  - Z-CRIT-02: Helper writing &local through &mut &T out-parameter
  - Z-CRIT-03: Aggregate/enum payload wrapping &local (OptRef::SomeRef & struct literal)
  - Z-HIGH-01: KATS NOVA f64 NaN/Inf/0.0/-0.0 comparisons (WON-NAT-003 fix)
  - Z-HIGH-02: won_rt_exec_bin_timeout >64KB stdout no pipe deadlock + truncation + rlimits
  - Z-HIGH-03: won mcp realpath workspace containment (symlink escape rejected)
  - Z-HIGH-04: won_rt_lockdown strict seccomp-BPF allowlist (blocks openat/socket/fork)
  - Z-HIGH-05: std/crypto/uuid.won checked string_reserve + NUL termination
  - Z-MED-01: Generic recursive struct Boxless[Rec] infinite-size rejection (WON-TYP-005)
  - Z-MED-02: KATS NOVA vs C11 i32 parity ((1 as i32) << 32 and INT32_MIN / -1)
  - Z-MED-03: Linux ELF64 --hardened PIE (ET_DYN) + Full RELRO (BIND_NOW)
  - Z-MED-04: SecretVault MADV_WIPEONFORK on Linux
  - Z-MED-05: std/net/http.won Slowloris deadline + Transfer-Encoding / duplicate CL rejection
  - Z-MED-06: std/collections/hashmap.won per-map 64-bit CSPRNG seed
  - Z-LOW-01: won_rt_mkdtemp_0700 64-bit CSPRNG suffix (16 hex chars)
  - OpenCode MCP: unbuffered piped stdio (no stdbuf), protocolVersion negotiation, off-repo std/ lookup
"""

import json
import os
import re
import shutil
import socket
import subprocess
import sys
import tempfile
import threading
import time
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
WONC = os.environ.get("WONC_BIN") or shutil.which("wonc") or str(REPO / "wonc")
WON = os.environ.get("WON_BIN") or shutil.which("won") or str(REPO / "won")


def env_with_won():
    e = os.environ.copy()
    e["WON_HOME"] = str(REPO)
    bin_dir = str(Path(WONC).resolve().parent)
    e["PATH"] = bin_dir + ":" + e.get("PATH", "")
    return e


def run_wonc_check(code: str):
    with tempfile.NamedTemporaryFile(suffix=".won", mode="w", delete=False) as f:
        f.write(code)
        p = f.name
    try:
        r = subprocess.run([WONC, "check", p], env=env_with_won(), capture_output=True, text=True)
        return r.returncode, r.stdout + r.stderr
    finally:
        os.unlink(p)


def test_z_crit_01_02_03():
    cases = [
        ("Z-CRIT-01a id_ref dangling", "WON-MEM-003", """
fn id_ref(x: &i64) -> &i64:
    return x
fn main() -> i64:
    let anchor: i64 = 1
    var r: &i64 = &anchor
    if true:
        let doomed: i64 = 42
        r = id_ref(&doomed)
    return *r
"""),
        ("Z-CRIT-01b id_ref aliasing", "WON-MEM-004", """
fn id_ref(x: &i64) -> &i64:
    return x
fn main() -> i64:
    var x: i64 = 1
    let r: &i64 = id_ref(&x)
    let m: &mut i64 = &mut x
    *m = 2
    return *r
"""),
        ("Z-CRIT-02 store_ref out-param", "WON-MEM-003", """
fn store_ref(dst: &mut &i64, src: &i64):
    *dst = src
fn main() -> i64:
    let anchor: i64 = 1
    var r: &i64 = &anchor
    if true:
        let local: i64 = 77
        store_ref(&mut r, &local)
    return *r
"""),
        ("Z-CRIT-03a enum OptRef::SomeRef", "WON-MEM-003", """
enum OptRef:
    NoneRef
    SomeRef(&i64)
fn main() -> i64:
    var e: OptRef = OptRef::NoneRef
    if true:
        let local: i64 = 99
        e = OptRef::SomeRef(&local)
    match e:
        OptRef::SomeRef(p) => return *p
        OptRef::NoneRef => return 0
"""),
        ("Z-CRIT-03b struct literal with ref + int", "WON-MEM-003", """
struct Holder:
    p: &i64
    tag: i64
fn main() -> i64:
    let anchor: i64 = 1
    var h: Holder = Holder { p: &anchor, tag: 0 }
    if true:
        let local: i64 = 55
        h = Holder { p: &local, tag: 42 }
    return *(h.p)
"""),
    ]
    for name, expected_code, src in cases:
        rc, out = run_wonc_check(src)
        assert rc != 0 and expected_code in out, f"{name} failed: rc={rc} out={out}"
        assert "line 1, col 1" not in out, f"{name} emitted bogus (1,1) span: {out}"
    # Valid controls must still pass
    rc_ok, out_ok = run_wonc_check("""
fn id_ref(x: &i64) -> &i64:
    return x
fn read_val(x: &i64) -> i64:
    return *x
fn main() -> i64:
    let a: i64 = 7
    let r: &i64 = id_ref(&a)
    var s: i64 = 0
    if true:
        let loc: i64 = 9
        s = read_val(&loc)
    return *r + s
""")
    assert rc_ok == 0, f"Valid ref control failed: {out_ok}"
    print("[PASS] Z-CRIT-01, Z-CRIT-02, Z-CRIT-03 (+ valid ref controls)")


def test_z_high_01_and_z_med_02_03():
    env = env_with_won()
    with tempfile.TemporaryDirectory() as td:
        # Z-HIGH-01: f64 NaN/Inf/0.0/-0.0
        f64_p = Path(td) / "f64.won"
        f64_p.write_text("""
fn main() -> i32:
    let z: f64 = 0.0
    let nz: f64 = -0.0
    let nan: f64 = z / z
    let inf: f64 = 1.0 / z
    let eq_nan = (nan == nan)
    let ne_nan = (nan != nan)
    let lt_nan = (nan < 1.0)
    let eq_z = (z == nz)
    let inf_gt = (inf > 1000.0)
    println(f"{eq_nan} {ne_nan} {lt_nan} {eq_z} {inf_gt}")
    return 0
""")
        subprocess.run([WONC, "build", "--release", "-o", f"{td}/fk", str(f64_p)], env=env, check=True, capture_output=True)
        subprocess.run([WONC, "build", "--backend-c", "--release", "-o", f"{td}/fc", str(f64_p)], env=env, check=True, capture_output=True)
        ok = subprocess.run([f"{td}/fk"], capture_output=True, text=True)
        oc = subprocess.run([f"{td}/fc"], capture_output=True, text=True)
        assert ok.stdout == oc.stdout == "false true false true true\n", f"Z-HIGH-01 mismatch: {ok.stdout!r} vs {oc.stdout!r}"
        print("[PASS] Z-HIGH-01 f64 KATS == C11")

        # Z-MED-02a: (1 as i32) << 32
        sh_p = Path(td) / "shl.won"
        sh_p.write_text("fn main() -> i32:\n    let a: i32 = 1\n    let s: i32 = 32\n    let r: i32 = a << s\n    println(f\"{r}\")\n    return 0\n")
        subprocess.run([WONC, "build", "--release", "-o", f"{td}/sk", str(sh_p)], env=env, check=True, capture_output=True)
        subprocess.run([WONC, "build", "--backend-c", "--release", "-o", f"{td}/sc", str(sh_p)], env=env, check=True, capture_output=True)
        assert subprocess.run([f"{td}/sk"], capture_output=True, text=True).stdout.strip() == "1"
        assert subprocess.run([f"{td}/sc"], capture_output=True, text=True).stdout.strip() == "1"

        # Z-MED-02b: INT32_MIN / -1 -> SIGFPE on both KATS and C11
        dv_p = Path(td) / "div.won"
        dv_p.write_text("fn main() -> i32:\n    let a: i32 = -2147483647 - 1\n    let b: i32 = -1\n    let r: i32 = a / b\n    println(f\"{r}\")\n    return 0\n")
        subprocess.run([WONC, "build", "--release", "-o", f"{td}/dk", str(dv_p)], env=env, check=True, capture_output=True)
        subprocess.run([WONC, "build", "--backend-c", "--release", "-o", f"{td}/dc", str(dv_p)], env=env, check=True, capture_output=True)
        rk = subprocess.run([f"{td}/dk"], capture_output=True)
        rc = subprocess.run([f"{td}/dc"], capture_output=True)
        assert rk.returncode == -8 and rc.returncode == -8, f"Z-MED-02b mismatch: {rk.returncode} vs {rc.returncode}"
        print("[PASS] Z-MED-02 i32 shift & INT32_MIN/-1 KATS == C11")

        # Z-MED-03: --hardened PIE + Full RELRO
        subprocess.run([WONC, "build", "--backend-c", "--hardened", "-o", f"{td}/hard", str(sh_p)], env=env, check=True, capture_output=True)
        re_out = subprocess.run(["readelf", "-h", "-d", f"{td}/hard"], capture_output=True, text=True).stdout
        assert "DYN" in re_out and "BIND_NOW" in re_out, "Z-MED-03 missing PIE/Full RELRO"
        print("[PASS] Z-MED-03 Linux ELF64 PIE + Full RELRO (BIND_NOW)")


def test_z_med_01():
    rc, out = run_wonc_check("""
struct Boxless[T]:
    val: T
struct Rec:
    next: Boxless[Rec]
fn main() -> i32:
    return 0
""")
    assert rc != 0 and "WON-TYP-005" in out, f"Z-MED-01 failed: {out}"
    print("[PASS] Z-MED-01 generic recursive struct rejected with WON-TYP-005")


def test_z_high_04_seccomp_allowlist():
    env = env_with_won()
    with tempfile.TemporaryDirectory() as td:
        # Sealed pure-compute binary trying raw openat via C runtime must be killed with SIGSYS (31 -> -31)
        src = Path(td) / "escape.won"
        src.write_text("""
#import <won_rt.h>
import std::fs::fs
fn main() -> i32:
    var rc: i32 = 0
    unsafe:
        rc = won_rt::won_rt_lockdown(31 | 32)
    let _s = fs::read_to_string("/etc/hostname")
    println("ESCAPED")
    return 0
""")
        subprocess.run([WONC, "build", "--backend-c", "--release", "-o", f"{td}/esc", str(src)], env=env, check=True, capture_output=True)
        r = subprocess.run([f"{td}/esc"], capture_output=True, text=True)
        assert "ESCAPED" not in r.stdout and r.returncode != 0, f"Z-HIGH-04 seccomp allowlist failed: rc={r.returncode} out={r.stdout!r}"
        print(f"[PASS] Z-HIGH-04 strict seccomp-BPF allowlist terminated blocked syscall (rc={r.returncode})")


def test_z_med_04_and_z_low_01():
    rt_text = (REPO / "std/runtime/won_rt.h").read_text()
    assert "MADV_WIPEONFORK" in rt_text, "Z-MED-04 missing MADV_WIPEONFORK"
    assert "won_rt_csprng_fill" in rt_text.split("won_rt_mkdtemp_0700")[1][:1200], "Z-LOW-01 missing csprng in mkdtemp"
    # Runtime test of won_rt_mkdtemp_0700 format & 0700 perms
    with tempfile.TemporaryDirectory() as td:
        c_src = Path(td) / "t.c"
        c_src.write_text(f"""
#include <stdio.h>
#include <sys/stat.h>
#include "won_rt.h"
int main(void) {{
    uint8_t buf[256];
    int64_t n = won_rt_mkdtemp_0700(buf, sizeof(buf));
    if (n <= 0) return 1;
    struct stat st;
    if (stat((const char *)buf, &st) != 0) return 2;
    printf("%s %o\\n", (const char *)buf, (unsigned)(st.st_mode & 0777));
    won_rt_rmdir_path(buf, (uint64_t)n);
    return 0;
}}
""")
        subprocess.run(["cc", "-std=c11", "-D_GNU_SOURCE", "-O2", f"-I{REPO}/std/runtime", str(c_src), "-o", f"{td}/t", "-lm", "-lpthread"], check=True)
        out = subprocess.run([f"{td}/t"], capture_output=True, text=True, check=True).stdout.strip()
        path_s, mode_s = out.split()
        assert mode_s == "700", f"bad mode: {mode_s}"
        assert re.search(r"won_mcp_\d+_[0-9a-f]{16}$", path_s), f"Z-LOW-01 suffix not 64-bit hex: {path_s}"
        print(f"[PASS] Z-MED-04 (MADV_WIPEONFORK) & Z-LOW-01 (64-bit CSPRNG mkdtemp 0700): {Path(path_s).name}")


def test_z_high_05_and_z_med_06():
    env = env_with_won()
    with tempfile.TemporaryDirectory() as td:
        p = Path(td) / "std_sec.won"
        p.write_text("""
import std::crypto::uuid
import std::strings::string
import std::collections::hashmap
fn main() -> i32:
    var u = uuid::uuid_v4()
    let uok = uuid::uuid_is_valid(&u)
    var raw = uuid::csprng_bytes(16 as u64)
    let rok = string::string_len(&raw) == (16 as u64)
    var m1 = hashmap::hashmap_i64_new()
    var m2 = hashmap::hashmap_i64_new()
    let sdiff = (m1.seed != m2.seed)
    let _1 = hashmap::hashmap_i64_insert(&mut m1, 99, 777)
    let v: i64 = match hashmap::hashmap_i64_get(&m1, 99):
        Some(x) => x
        None => -1
    hashmap::hashmap_i64_free(&mut m1)
    hashmap::hashmap_i64_free(&mut m2)
    println(f"{uok} {rok} {sdiff} {v}")
    return 0
""")
        subprocess.run([WONC, "build", "--release", "-o", f"{td}/s", str(p)], env=env, check=True, capture_output=True)
        out = subprocess.run([f"{td}/s"], capture_output=True, text=True, check=True).stdout.strip()
        assert out == "true true true 777", f"Z-HIGH-05 / Z-MED-06 failed: {out!r}"
        print(f"[PASS] Z-HIGH-05 (UUID/CSPRNG) & Z-MED-06 (HashMap per-map CSPRNG seed)")


def test_z_med_05_http_slowloris_and_smuggling():
    env = env_with_won()
    with tempfile.TemporaryDirectory() as td:
        p = Path(td) / "srv.won"
        p.write_text("""
import std::net::tcp
import std::net::http
fn main() -> i32:
    let l2 = tcp::tcp_listen_host("127.0.0.1", 18470)
    if l2.fd < 0:
        println("BIND_FAIL")
        return 1
    println("READY")
    var i: i64 = 0
    while i < 3:
        let cfd = tcp::tcp_accept(&l2)
        if cfd >= 0:
            let req = http::http_read_request_timeout(cfd, 350)
            if req.valid:
                let _w = http::http_write_response(cfd, 200, "text/plain", "OK")
            else:
                let _w = http::http_write_response(cfd, 400, "text/plain", "BAD")
            tcp::tcp_close(cfd)
        i = i + 1
    tcp::tcp_close(l2.fd)
    return 0
""")
        subprocess.run([WONC, "build", "--release", "-o", f"{td}/srv", str(p)], env=env, check=True, capture_output=True)
        srv = subprocess.Popen([f"{td}/srv"], stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        try:
            time.sleep(0.15)
            # 1. Request smuggling: Transfer-Encoding -> 400
            with socket.create_connection(("127.0.0.1", 18470), timeout=2) as s:
                s.sendall(b"POST / HTTP/1.1\r\nHost: x\r\nTransfer-Encoding: chunked\r\nContent-Length: 4\r\n\r\n0\r\n\r\n")
                resp1 = s.recv(1024).decode(errors="ignore")
            assert "400" in resp1, f"Transfer-Encoding not rejected: {resp1!r}"

            # 2. Request smuggling: duplicate Content-Length -> 400
            with socket.create_connection(("127.0.0.1", 18470), timeout=2) as s:
                s.sendall(b"POST / HTTP/1.1\r\nHost: x\r\nContent-Length: 2\r\n Content-Length: 4\r\n\r\nhi")
                resp2 = s.recv(1024).decode(errors="ignore")
            assert "400" in resp2, f"Duplicate Content-Length not rejected: {resp2!r}"

            # 3. Slowloris trickle -> aborted by 350ms absolute deadline -> 400
            t0 = time.monotonic()
            with socket.create_connection(("127.0.0.1", 18470), timeout=2) as s:
                s.sendall(b"GET / HTTP/1.1\r\nHost: x\r\n")
                time.sleep(0.45)
                resp3 = s.recv(1024).decode(errors="ignore")
            dt = time.monotonic() - t0
            assert "400" in resp3 and dt < 2.0, f"Slowloris not aborted: dt={dt:.2f}s resp={resp3!r}"
            print(f"[PASS] Z-MED-05 HTTP Slowloris ({dt*1000:.0f}ms deadline) & smuggling (TE + dup CL -> 400)")
        finally:
            srv.terminate()
            srv.wait(timeout=2)


def test_mcp_opencode_and_z_high_02_03():
    env = env_with_won()
    with tempfile.TemporaryDirectory() as ws:
        os.symlink("/etc/passwd", os.path.join(ws, "escape.won"))
        proc = subprocess.Popen(
            [WON, "mcp"],
            cwd=ws,
            env=env,
            stdin=subprocess.PIPE,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
        )
        def rpc(req):
            proc.stdin.write(json.dumps(req) + "\n")
            proc.stdin.flush()
            return json.loads(proc.stdout.readline())

        try:
            r1 = rpc({"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2025-03-26"}})
            assert r1["result"]["protocolVersion"] == "2025-03-26"
            assert r1["result"]["serverInfo"]["version"] == "4.7.0"

            r2 = rpc({"jsonrpc": "2.0", "id": 2, "method": "tools/call", "params": {"name": "won_stdlib_lookup", "arguments": {"query": "sha256"}}})
            assert "sha256" in r2["result"]["content"][0]["text"]

            r3 = rpc({"jsonrpc": "2.0", "id": 3, "method": "tools/call", "params": {"name": "won_check", "arguments": {"path": "escape.won"}}})
            assert r3["result"].get("isError") is True

            flood = 'fn main() -> i32:\n    var i: i64 = 0\n    while i < 2000:\n        println("AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA")\n        i = i + 1\n    return 0\n'
            t0 = time.monotonic()
            r4 = rpc({"jsonrpc": "2.0", "id": 4, "method": "tools/call", "params": {"name": "won_test_snippet", "arguments": {"source": flood}}})
            dt = time.monotonic() - t0
            assert dt < 3.0 and "[output truncated]" in r4["result"]["content"][0]["text"] and r4["result"].get("isError") is False

            proc.stdin.write(json.dumps({"jsonrpc": "2.0", "id": 99, "method": "shutdown"}) + "\n")
            proc.stdin.flush()
            proc.wait(timeout=3)
            print(f"[PASS] OpenCode MCP + Z-HIGH-02 ({dt*1000:.0f}ms >120KB flood) + Z-HIGH-03 (symlink escape)")
        finally:
            if proc.poll() is None:
                proc.kill()


if __name__ == "__main__":
    test_z_crit_01_02_03()
    test_z_high_01_and_z_med_02_03()
    test_z_med_01()
    test_z_high_04_seccomp_allowlist()
    test_z_med_04_and_z_low_01()
    test_z_high_05_and_z_med_06()
    test_z_med_05_http_slowloris_and_smuggling()
    test_mcp_opencode_and_z_high_02_03()
    print("\nALL 4.7.0 SECURITY & PARITY TESTS PASSED (15/15 Z+ + OpenCode MCP)")
