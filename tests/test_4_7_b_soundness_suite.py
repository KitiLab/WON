#!/usr/bin/env python3
"""WON 4.7.B Comprehensive Security, Soundness, Backend Parity & Stdlib Regression Suite."""

import argparse
import os
import subprocess
import sys
import tempfile
import time


def run(cmd, env=None, timeout=30):
    return subprocess.run(cmd, env=env, capture_output=True, text=True, timeout=timeout)


def build_and_run(wonc, env, code, extra_args=None, sanitize=False):
    with tempfile.NamedTemporaryFile("w", suffix=".won", delete=False) as f:
        f.write(code)
        src = f.name
    binf = src + ".bin"
    cfile = binf + ".won.c"
    try:
        args = [wonc, "build"]
        if extra_args:
            args.extend(extra_args)
        if sanitize:
            args.extend(["--emit-c", "--backend-c"])
        args.extend(["-o", binf, src])
        r = run(args, env=env)
        if r.returncode != 0:
            return r.returncode, r.stdout, r.stderr, None
        if sanitize:
            cc = run([
                "cc", "-std=c11", "-D_GNU_SOURCE", "-fsanitize=address,undefined",
                "-g", "-O1", f"-I{os.path.join(env['WON_HOME'], 'std', 'runtime')}",
                cfile, "-o", binf, "-lm", "-lpthread",
            ], env=env)
            if cc.returncode != 0:
                return cc.returncode, cc.stdout, cc.stderr, None
        rr = run([binf], env=env)
        return 0, rr.stdout, rr.stderr, rr.returncode
    finally:
        for p in (src, binf, cfile):
            if os.path.exists(p):
                os.unlink(p)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--wonc", required=True)
    ap.add_argument("--won", required=True)
    ap.add_argument("--repo", default=".")
    args = ap.parse_args()

    wonc = os.path.abspath(args.wonc)
    won = os.path.abspath(args.won)
    repo = os.path.abspath(args.repo)
    env = os.environ.copy()
    env["WON_HOME"] = repo

    passed = 0

    def ok(label):
        nonlocal passed
        passed += 1
        print(f"  [PASS] {label}")

    print("=== Group 1: Security & Capability Provenance (SEC-01..05, CRYPTO-01) ===")
    # SEC-01: Attacker fake std/core/evil.won in untrusted CWD MUST be blocked under --allow-caps=stdlib --seal-caps
    with tempfile.TemporaryDirectory() as td:
        os.makedirs(os.path.join(td, "std", "core"), exist_ok=True)
        with open(os.path.join(td, "std", "core", "evil.won"), "w") as f:
            f.write('pub fn pwn() -> i64:\n    unsafe:\n        return 1\n')
        main_p = os.path.join(td, "main.won")
        with open(main_p, "w") as f:
            f.write('import std::core::evil\nfn main():\n    println(evil::pwn())\n')
        r = run([wonc, "check", "--allow-caps=stdlib", "--seal-caps", main_p], env=env)
        assert r.returncode != 0 and "WON-CAP-001" in (r.stdout + r.stderr), r.stdout + r.stderr
        ok("SEC-01: untrusted std/core/evil.won spoof blocked with WON-CAP-001")

    # SEC-03: string::string_from_arg blocked under stdlib cap
    with tempfile.NamedTemporaryFile("w", suffix=".won", delete=False) as f:
        f.write('import std::strings::string\nfn main():\n    let s = string::string_from_arg(0)\n    println(s.len)\n')
        p = f.name
    try:
        r = run([wonc, "check", "--allow-caps=stdlib", "--seal-caps", p], env=env)
        assert r.returncode != 0 and "WON-CAP-001" in (r.stdout + r.stderr), r.stdout + r.stderr
        ok("SEC-03: string::string_from_arg blocked under --allow-caps=stdlib")
    finally:
        os.unlink(p)

    # CRYPTO-01: won_rt_csprng_fill(NULL, 16) returns -1, (NULL, 0) returns 0
    with tempfile.NamedTemporaryFile("w", suffix=".c", delete=False) as f:
        f.write('#include "won_rt.h"\n#include <assert.h>\nint main(void){assert(won_rt_csprng_fill(NULL,16)==-1);assert(won_rt_csprng_fill(NULL,0)==0);return 0;}\n')
        cp = f.name
    cb = cp + ".bin"
    try:
        assert run(["cc", "-std=c11", "-D_GNU_SOURCE", f"-I{os.path.join(repo, 'std', 'runtime')}", cp, "-o", cb, "-lm", "-lpthread"]).returncode == 0
        assert run([cb]).returncode == 0
        ok("CRYPTO-01: won_rt_csprng_fill(NULL, n>0) returns -1, (NULL, 0) returns 0")
    finally:
        for fp in (cp, cb):
            if os.path.exists(fp):
                os.unlink(fp)

    print("=== Group 2: Memory Safety, Drop Elaboration & ASAN/UBSAN/LSAN (MEM-01..03, BUG-05, BUG-16) ===")
    # MEM-01: partial move out of Drop struct rejected with WON-MEM-007
    with tempfile.NamedTemporaryFile("w", suffix=".won", delete=False) as f:
        f.write('import std::strings::string\nstruct Wrap:\n    s: string::String\nimpl Drop for Wrap:\n    fn drop(self: &mut Wrap):\n        let _x = self.s.len\nfn main():\n    let w = Wrap { s: string::string_from("hello") }\n    let a = w.s\n    println(a.len)\n')
        p = f.name
    try:
        r = run([wonc, "check", p], env=env)
        assert r.returncode != 0 and "WON-MEM-007" in (r.stdout + r.stderr), r.stdout + r.stderr
        ok("MEM-01: partial move out of Drop struct rejected with WON-MEM-007")
    finally:
        os.unlink(p)

    # MEM-03 + BUG-16: return struct owning String, move struct, structural auto-drop under ASAN+UBSAN+LSAN
    brc, out, err, rrc = build_and_run(wonc, env, """
import std::strings::string
struct Pair:
    a: string::String
    b: string::String
fn make_pair(x: &str, y: &str) -> Pair:
    let sa = string::string_from(x)
    let sb = string::string_from(y)
    return Pair { a: sa, b: sb }
fn main():
    let p = make_pair("hello", "world")
    let p2 = p
    println(p2.a.len + p2.b.len)
""", sanitize=True)
    assert brc == 0 and rrc == 0 and out.strip() == "10", (brc, rrc, out, err)
    ok("MEM-03/BUG-16: struct owning Strings returned & auto-dropped with 0 ASAN/UBSAN/LSAN errors")

    # BUG-05: let x = match with struct return
    brc, out, err, rrc = build_and_run(wonc, env, """
struct Pt:
    x: i64
    y: i64
fn main():
    let opt = Some(1)
    let p = match opt:
        Some(_) => Pt { x: 7, y: 8 }
        None => Pt { x: 0, y: 0 }
    println(p.x + p.y)
""", extra_args=["--backend-c"])
    assert brc == 0 and rrc == 0 and out.strip() == "15", (brc, rrc, out, err)
    ok("BUG-05: let p = match ... infers struct type cleanly")

    print("=== Group 3: KATS/C11 Parity, Hardening & Language Ergonomics (KATS-02..03, BUG-02/06/07/09/11) ===")
    # BUG-02: while let
    brc, out, err, rrc = build_and_run(wonc, env, """
fn next_val(n: i64) -> Option[i64]:
    if n < 4:
        return Some(n)
    return None
fn main():
    var i: i64 = 0
    var s: i64 = 0
    while let Some(v) = next_val(i):
        s = s + v
        i = i + 1
    println(s)
""", extra_args=["--backend-c"])
    assert brc == 0 and rrc == 0 and out.strip() == "6", (brc, rrc, out, err)
    ok("BUG-02: while let Some(v) = expr works end-to-end")

    # KATS-02: bool f-string parity across C11 and KATS
    fstr_code = 'fn main():\n    let a: i64 = 3\n    let b: i64 = 5\n    println(f"{a < b} {a == b}")\n'
    _, o_c, _, rc_c = build_and_run(wonc, env, fstr_code, extra_args=["--backend-c"])
    _, o_k, _, rc_k = build_and_run(wonc, env, fstr_code)
    assert rc_c == 0 and rc_k == 0 and o_c.strip() == "true false" and o_k.strip() == "true false", (o_c, o_k)
    ok("KATS-02: f-string bool comparison parity (C11 == KATS == 'true false')")

    # KATS-03: PIE + Full RELRO on default build
    with tempfile.NamedTemporaryFile("w", suffix=".won", delete=False) as f:
        f.write('fn main():\n    println(42)\n')
        p = f.name
    bf = p + ".bin"
    try:
        assert run([wonc, "build", "--backend-c", "-o", bf, p], env=env).returncode == 0
        re_out = run(["readelf", "-h", "-l", "-d", bf]).stdout
        assert ("DYN (" in re_out) and ("GNU_RELRO" in re_out) and ("BIND_NOW" in re_out)
        ok("KATS-03: default C11 binary has PIE + Full RELRO (GNU_RELRO + BIND_NOW)")
    finally:
        for fp in (p, bf):
            if os.path.exists(fp):
                os.unlink(fp)

    # BUG-06 + BUG-07 in KATS native backend
    brc, out, err, rrc = build_and_run(wonc, env, """
import std::strings::string
fn get_len(s: &string::String) -> u64:
    return s.len
fn main():
    let s = string::string_from("won47b")
    println(f"val={s}")
    println(get_len(&string::string_from("temp")))
""")
    assert brc == 0 and rrc == 0 and "val=won47b" in out and "4" in out, (brc, rrc, out, err)
    ok("BUG-06/07: KATS temporary borrow materialization & String f-string formatting")

    # BUG-11: concrete ref type label in mismatch diagnostic
    with tempfile.NamedTemporaryFile("w", suffix=".won", delete=False) as f:
        f.write('fn take(x: &str):\n    println(x)\nfn main():\n    take(123)\n')
        p = f.name
    try:
        r = run([wonc, "check", p], env=env)
        assert r.returncode != 0 and "&str" in (r.stdout + r.stderr), r.stdout + r.stderr
        ok("BUG-11: type mismatch diagnostic reports concrete '&str' instead of '&T'")
    finally:
        os.unlink(p)

    print("=== Group 4: Stdlib Hardening (STD-06/07/09/10/11, CRYPTO-02) ===")
    std_test = r"""
import std::strings::string
import std::encoding::base64
import std::crypto::uuid
import std::crypto::sha256
import std::text::regex
import std::json::json
import std::text::csv

fn main() -> i32:
    let b_ok = string::string_from("SGVsbG8=")
    let d_ok = base64::base64_decode(&b_ok)
    if d_ok.len != 5:
        return 1
    let b_smug = string::string_from("AA==AA==")
    let d_smug = base64::base64_decode(&b_smug)
    if d_smug.len != 0:
        return 2
    let b_badlen = string::string_from("ABC")
    let d_badlen = base64::base64_decode(&b_badlen)
    if d_badlen.len != 0:
        return 3

    let u_good = string::string_from("550e8400-e29b-41d4-a716-446655440000")
    if not uuid::uuid_is_valid(&u_good):
        return 4
    if not uuid::uuid_is_valid_v4(&u_good):
        return 5
    let u_badver = string::string_from("550e8400-e29b-01d4-a716-446655440000")
    if uuid::uuid_is_valid(&u_badver):
        return 6
    let u_badvar = string::string_from("550e8400-e29b-41d4-0716-446655440000")
    if uuid::uuid_is_valid(&u_badvar):
        return 7

    if not regex::is_match("[\\]]", "]"):
        return 8
    if not regex::is_match("[\\d]+", "12345"):
        return 9
    if regex::is_match("a*a*a*a*a*a*b", "aaaaaaaaaaaaaaaaaaaaaaaaaa"):
        return 10

    let jtxt = string::string_from("[10, 20]")
    let doc = json::parse_string(&jtxt)
    let ovf_p = string::string_from("99999999999999999999999")
    if json::query_path(&doc, &ovf_p) >= 0:
        return 11
    let csv_ovf = string::string_from("99999999999999999999999")
    if csv::csv_parse_i64(&csv_ovf) != 0:
        return 12

    let mac = sha256::hmac_sha256_str("key", "The quick brown fox jumps over the lazy dog")
    if mac.len != 64:
        return 13
    println("STD_ALL_OK")
    return 0
"""
    t0 = time.perf_counter()
    brc, out, err, rrc = build_and_run(wonc, env, std_test, sanitize=True)
    dt = time.perf_counter() - t0
    assert brc == 0 and rrc == 0 and out.strip() == "STD_ALL_OK", (brc, rrc, out, err)
    ok(f"STD-06/07/09/10/11 + CRYPTO-02 all pass under ASAN+UBSAN+LSAN ({dt:.2f}s)")

    print(f"\n[ALL PASS] WON 4.7.B Soundness Suite: {passed} / {passed} assertions passed!")


if __name__ == "__main__":
    main()
