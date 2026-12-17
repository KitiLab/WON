#!/usr/bin/env python3
"""Go-free self-hosted compiler verification suite for WON (ADR-010)."""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import tempfile
import time
from pathlib import Path

POSITIVE_CASES = [
    (
        "ret_const",
        "fn main() -> i32:\n    return 42\n",
        42,
        "",
    ),
    (
        "arith_and_while",
        (
            "fn main() -> i32:\n"
            "    var s: i32 = 0\n"
            "    var i: i32 = 1\n"
            "    while i <= 5:\n"
            "        s = s + i\n"
            "        i = i + 1\n"
            "    return s\n"
        ),
        15,
        "",
    ),
    (
        "recursion_fib",
        (
            "fn fib(n: i32) -> i32:\n"
            "    if n <= 1:\n"
            "        return n\n"
            "    return fib(n - 1) + fib(n - 2)\n\n"
            "fn main() -> i32:\n"
            "    return fib(7)\n"
        ),
        13,
        "",
    ),
    (
        "struct_and_enum",
        (
            "struct Pair:\n"
            "    a: i32\n"
            "    b: i32\n\n"
            "enum Mode:\n"
            "    Add\n"
            "    Sub\n\n"
            "fn apply(p: Pair, m: Mode) -> i32:\n"
            "    return match m:\n"
            "        Mode::Add => p.a + p.b\n"
            "        Mode::Sub => p.a - p.b\n\n"
            "fn main() -> i32:\n"
            "    let p = Pair { a: 20, b: 7 }\n"
            "    return apply(p, Mode::Sub)\n"
        ),
        13,
        "",
    ),
    (
        "short_circuit_and_or",
        (
            "fn main() -> i32:\n"
            "    var x: i32 = 0\n"
            "    if x == 0 or (10 / x) > 0:\n"
            "        x = 7\n"
            "    if x == 7 and x > 3:\n"
            "        return 9\n"
            "    return 1\n"
        ),
        9,
        "",
    ),
]

NEGATIVE_CASES = [
    (
        "bad_syntax",
        "check",
        "fn main( -> i32:\n    return 0\n",
    ),
    (
        "unsafe_ffi_without_unsafe",
        "check",
        "#import <won_rt.h>\nfn main() -> i32:\n    let _p = won_rt::won_rt_alloc(8 as u64)\n    return 0\n",
    ),
    (
        "undef_var",
        "build",
        "fn main() -> i32:\n    return unknown_var\n",
    ),
    (
        "type_mismatch_assign",
        "build",
        "fn main() -> i32:\n    let x: i32 = \"hello\"\n    return x\n",
    ),
]


def run_cmd(cmd: list[str], cwd: Path | None = None) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, cwd=cwd, text=True, capture_output=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="Run Go-free WON self-hosted tests.")
    parser.add_argument("--wonc", required=True, help="Path to wonc2/wonc3 binary")
    parser.add_argument("--wonc0", default="", help="Optional wonc0 binary for differential & bench checks")
    parser.add_argument("--asan", action="store_true", help="Compile & run generated C11 under ASan/UBSan")
    args = parser.parse_args()

    wonc = Path(args.wonc).resolve()
    repo_root = Path(__file__).resolve().parent.parent
    cc = os.environ.get("CC", "clang" if sys.platform == "darwin" else "gcc")

    if not wonc.exists():
        print(f"ERROR: wonc binary not found: {wonc}", file=sys.stderr)
        return 2

    with tempfile.TemporaryDirectory(prefix="wonc_selfhosted_test_") as tmp:
        tmp_dir = Path(tmp)

        # 1. CLI version & self-check
        res = run_cmd([str(wonc), "version"], cwd=repo_root)
        assert res.returncode == 0, f"version failed: {res.stderr}"
        assert ("wonc version" in res.stdout or "selfhosted" in res.stdout), f"unexpected version output: {res.stdout}"
        print(f"[PASS] version: {res.stdout.splitlines()[0]}")

        res = run_cmd([str(wonc), "check", "compiler/wonc/main.won"], cwd=repo_root)
        assert res.returncode == 0, f"self check failed: {res.stdout}\n{res.stderr}"
        print("[PASS] check compiler/wonc/main.won")

        # 1b. WP6-WP8 regression: real ownership_checked/drop_elaborated/tir_verified=true and real borrow rejection
        jchk = run_cmd([str(wonc), "check", "--format=json", "compiler/wonc/main.won"], cwd=repo_root)
        assert jchk.returncode == 0, f"json check failed: {jchk.stdout}\n{jchk.stderr}"
        jdata = json.loads(jchk.stdout)
        assert jdata["facts"]["ownership_checked"] is True, f"expected ownership_checked=true, got {jdata}"
        assert jdata["facts"]["drop_elaborated"] is True, f"expected drop_elaborated=true, got {jdata}"
        assert jdata["facts"]["tir_verified"] is True, f"expected tir_verified=true, got {jdata}"
        print("[PASS] regression/verified_ownership_flags (ownership_checked=true, drop_elaborated=true, tir_verified=true)")

        schk = run_cmd([str(wonc), "check", "--strict-ownership", "--format=json", "compiler/wonc/main.won"], cwd=repo_root)
        assert schk.returncode == 0, f"strict-ownership check failed: {schk.stdout}\n{schk.stderr}"
        print("[PASS] regression/strict_ownership_check_passes")

        gate_src = tmp_dir / "gate_probe.won"
        gate_src.write_text("fn main() -> i32:\n    return 0\n", encoding="utf-8")
        gb = run_cmd([str(wonc), "build", "--dump-tir", "-o", str(tmp_dir / "gate_probe"), str(gate_src)], cwd=repo_root)
        assert gb.returncode == 0 and "TIR(verified=true" in gb.stdout, (
            f"default build with --dump-tir should pass with verified TIR, got rc={gb.returncode}: {gb.stdout}{gb.stderr}"
        )
        print("[PASS] regression/default_verified_build_and_dump_tir")

        neg_borrow_cases = [
            ("neg_use_after_move", "WON-MEM-001", "struct B:\n    v: i64\nfn take(b: B) -> i64:\n    return b.v\nfn main() -> i32:\n    let x = B { v: 1 }\n    let _a = take(x)\n    let _b = take(x)\n    return 0\n"),
            ("neg_return_local_ref", "WON-MEM-003", "fn bad() -> &i64:\n    let x: i64 = 1\n    return &x\nfn main() -> i32:\n    return 0\n"),
            ("neg_double_mut_borrow", "WON-MEM-005", "fn pair(a: &mut i64, b: &mut i64) -> i64:\n    return 0\nfn main() -> i32:\n    var x: i64 = 1\n    let r1 = &mut x\n    let r2 = &mut x\n    let _v = pair(r1, r2)\n    return 0\n"),
        ]
        for bname, bcode, bsrc in neg_borrow_cases:
            bp = tmp_dir / f"{bname}.won"
            bp.write_text(bsrc, encoding="utf-8")
            bres = run_cmd([str(wonc), "build", "-o", str(tmp_dir / bname), str(bp)], cwd=repo_root)
            assert bres.returncode != 0 and bcode in (bres.stdout + bres.stderr), (
                f"{bname} should fail with {bcode}, got rc={bres.returncode}: {bres.stdout}{bres.stderr}"
            )
            print(f"[PASS] regression/{bname} ({bcode})")

        # 2. Positive cases (+ optional differential against wonc0 + ASan/UBSan)
        for name, src, exp_rc, exp_out in POSITIVE_CASES:
            src_path = tmp_dir / f"{name}.won"
            bin_path = tmp_dir / name
            src_path.write_text(src, encoding="utf-8")

            b = run_cmd(([str(wonc), "build", "--backend-c", "-o", str(bin_path), str(src_path)] if args.asan else [str(wonc), "build", "-o", str(bin_path), str(src_path)]), cwd=repo_root)
            assert b.returncode == 0, f"{name} build failed:\n{b.stdout}\n{b.stderr}"

            r = run_cmd([str(bin_path)], cwd=tmp_dir)
            assert r.returncode == exp_rc, f"{name} rc={r.returncode}, expected {exp_rc}"
            assert r.stdout == exp_out, f"{name} stdout={r.stdout!r}, expected {exp_out!r}"

            if args.wonc0:
                bin0 = tmp_dir / f"{name}_wonc0"
                b0 = run_cmd([args.wonc0, "build", "--no-cache", "-o", str(bin0), str(src_path)], cwd=repo_root)
                assert b0.returncode == 0, f"{name} wonc0 build failed:\n{b0.stdout}\n{b0.stderr}"
                r0 = run_cmd([str(bin0)], cwd=tmp_dir)
                assert r0.returncode == r.returncode and r0.stdout == r.stdout, (
                    f"{name} differential mismatch: wonc0=({r0.returncode}, {r0.stdout!r}) "
                    f"wonc2=({r.returncode}, {r.stdout!r})"
                )

            if args.asan:
                c_path = Path(f"{src_path}.c")
                assert c_path.exists(), f"missing emitted C file: {c_path}"
                asan_bin = tmp_dir / f"{name}_asan"
                ac = run_cmd(
                    [
                        cc,
                        "-std=c11",
                        "-fsanitize=address,undefined",
                        "-fno-omit-frame-pointer",
                        f"-I{repo_root / 'std' / 'runtime'}",
                        str(c_path),
                        "-o",
                        str(asan_bin),
                    ],
                    cwd=repo_root,
                )
                assert ac.returncode == 0, f"{name} ASan compile failed:\n{ac.stderr}"
                ar = run_cmd([str(asan_bin)], cwd=tmp_dir)
                assert ar.returncode == exp_rc, f"{name} ASan run failed: rc={ar.returncode} stderr={ar.stderr}"

            print(f"[PASS] positive/{name} (rc={exp_rc})")

        # 3. Negative cases
        for name, mode, src in NEGATIVE_CASES:
            src_path = tmp_dir / f"neg_{name}.won"
            src_path.write_text(src, encoding="utf-8")
            cmd = [str(wonc), mode]
            if mode == "build":
                cmd.extend(["--allow-unverified-ownership", "-o", str(tmp_dir / f"neg_{name}")])
            cmd.append(str(src_path))
            chk = run_cmd(cmd, cwd=repo_root)
            assert chk.returncode != 0, f"negative/{name} ({mode}) unexpectedly passed"
            print(f"[PASS] negative/{name} ({mode} rejected rc={chk.returncode})")

        # Missing file check
        miss = run_cmd([str(wonc), "check", str(tmp_dir / "does_not_exist.won")], cwd=repo_root)
        assert miss.returncode != 0, "missing file unexpectedly succeeded"
        print(f"[PASS] negative/missing_file (rejected rc={miss.returncode})")

    print("ALL SELF-HOSTED CHECKS PASSED")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
