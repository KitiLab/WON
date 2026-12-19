#!/usr/bin/env python3
"""Differential KATS-vs-C11 compiler fuzzer for WON v4.7.0+.

Generates randomized valid WON programs (i64/i32 arithmetic, bit shifts,
f64 IEEE-754 NaN/Inf/signed-zero comparisons, loops, branches, helper calls)
and verifies that KATS NOVA native output matches --backend-c output
(exit code + stdout) on every single program.
"""

from __future__ import annotations

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import os
import random
import subprocess
import sys
import tempfile
from pathlib import Path


def gen_program(rng: random.Random) -> str:
    a0 = rng.randint(-50, 50)
    b0 = rng.randint(1, 30)
    c0 = rng.randint(-20, 20)
    iters = rng.randint(3, 18)
    op1 = rng.choice(["+", "-", "*"])
    op2 = rng.choice(["+", "-", "^"])
    div_const = rng.randint(2, 9)
    cmp_op = rng.choice(["<", "<=", ">", ">=", "==", "!="])
    sh_amt = rng.choice([0, 1, 7, 15, 31, 32, 33, 63])
    i32_seed = rng.randint(-1000, 1000)
    fcmp = rng.choice(["==", "!=", "<", "<=", ">", ">="])
    fval = rng.choice(["0.0", "-0.0", "1.5", "-3.25"])
    return f"""fn helper(x: i64, y: i64) -> i64:
    var acc: i64 = x {op1} y
    if acc {cmp_op} {c0}:
        acc = acc + (y * 3)
    else:
        acc = acc - (x / {div_const})
    return acc

fn main() -> i32:
    var s: i64 = {a0}
    var i: i64 = 0
    while i < {iters}:
        let t = helper(s + i, {b0} + (i % {div_const}))
        s = (s {op2} t) + (i * 2)
        if s > 100000 or s < -100000:
            s = s % 9973
        i = i + 1
    let a32: i32 = {i32_seed}
    let sh32: i32 = {sh_amt}
    let r32: i32 = (a32 << sh32) ^ (a32 >> sh32)
    let z: f64 = 0.0
    let nan: f64 = z / z
    let inf: f64 = 1.0 / z
    let fc1: bool = (nan {fcmp} nan)
    let fc2: bool = (z == -0.0)
    let fc3: bool = (inf > {fval})
    println(f"{{s}} {{r32}} {{fc1}} {{fc2}} {{fc3}}")
    return 0
"""


def run_one(idx: int, src: str, wonc: str, release: bool, env: dict) -> tuple[int, bool, str]:
    with tempfile.TemporaryDirectory() as td:
        wf = Path(td) / "p.won"
        kb = Path(td) / "k"
        cb = Path(td) / "c"
        wf.write_text(src)
        k_cmd = [wonc, "build"] + (["--release"] if release else []) + ["-o", str(kb), str(wf)]
        c_cmd = [wonc, "build", "--backend-c"] + (["--release"] if release else []) + ["-o", str(cb), str(wf)]
        rk = subprocess.run(k_cmd, env=env, capture_output=True, text=True)
        if rk.returncode != 0:
            return idx, False, f"KATS build failed: {rk.stdout}{rk.stderr}"
        rc = subprocess.run(c_cmd, env=env, capture_output=True, text=True)
        if rc.returncode != 0:
            return idx, False, f"C11 build failed: {rc.stdout}{rc.stderr}"
        ek = subprocess.run([str(kb)], capture_output=True, text=True)
        ec = subprocess.run([str(cb)], capture_output=True, text=True)
        if ek.returncode != ec.returncode or ek.stdout != ec.stdout:
            return idx, False, f"MISMATCH: KATS=({ek.returncode}, {ek.stdout!r}) vs C11=({ec.returncode}, {ec.stdout!r})"
        return idx, True, ""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--wonc", default="./wonc")
    ap.add_argument("--count", type=int, default=30)
    ap.add_argument("--seed", type=int, default=470)
    ap.add_argument("--release", action="store_true")
    ap.add_argument("--jobs", type=int, default=4)
    args = ap.parse_args()

    rng = random.Random(args.seed)
    progs = [(i, gen_program(rng)) for i in range(args.count)]
    env = os.environ.copy()
    env.setdefault("WON_HOME", str(Path(__file__).resolve().parent.parent.parent))

    passed = 0
    with ThreadPoolExecutor(max_workers=max(1, args.jobs)) as ex:
        futs = [ex.submit(run_one, i, s, args.wonc, args.release, env) for i, s in progs]
        for f in as_completed(futs):
            idx, ok, err = f.result()
            if not ok:
                print(f"[FAIL] case #{idx}: {err}", file=sys.stderr)
                return 1
            passed += 1
    print(f"diff_kats_c11: {passed}/{args.count} PASSED (seed={args.seed}, release={args.release})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
