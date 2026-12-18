#!/usr/bin/env python3
"""Differential KATS-vs-C11 compiler fuzzer for WON v4.5.0+.

Generates randomized valid WON programs (arithmetic, loops, branches, helper
calls, bit ops) and verifies that KATS native output matches --backend-c output
(exit code + stdout) on every single program.
"""

from __future__ import annotations

import argparse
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
    println(s)
    return 0
"""


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--wonc", required=True)
    ap.add_argument("--count", type=int, default=30)
    ap.add_argument("--seed", type=int, default=20261218)
    args = ap.parse_args()

    wonc = Path(args.wonc).resolve()
    rng = random.Random(args.seed)
    with tempfile.TemporaryDirectory(prefix="won_diff_fuzz_") as td:
        tdp = Path(td)
        for idx in range(args.count):
            src = tdp / f"p_{idx}.won"
            src.write_text(gen_program(rng), encoding="utf-8")
            bin_kats = tdp / f"p_{idx}_kats"
            bin_c = tdp / f"p_{idx}_c"

            r_k = subprocess.run([str(wonc), "build", "-o", str(bin_kats), str(src)], capture_output=True, text=True)
            if r_k.returncode != 0:
                print(f"[FAIL] KATS build failed on case {idx}:\n{r_k.stdout}\n{r_k.stderr}", file=sys.stderr)
                return 1
            r_c = subprocess.run([str(wonc), "build", "--backend-c", "-o", str(bin_c), str(src)], capture_output=True, text=True)
            if r_c.returncode != 0:
                print(f"[FAIL] C11 build failed on case {idx}:\n{r_c.stdout}\n{r_c.stderr}", file=sys.stderr)
                return 1

            o_k = subprocess.run([str(bin_kats)], capture_output=True, text=True)
            o_c = subprocess.run([str(bin_c)], capture_output=True, text=True)
            if o_k.returncode != o_c.returncode or o_k.stdout != o_c.stdout:
                print(
                    f"[FAIL] Differential mismatch on case {idx}!\n"
                    f"KATS rc={o_k.returncode} out={o_k.stdout!r}\n"
                    f"C11  rc={o_c.returncode} out={o_c.stdout!r}\n"
                    f"Source:\n{src.read_text(encoding='utf-8')}",
                    file=sys.stderr,
                )
                return 1

    print(f"[PASS] Differential KATS-vs-C11 fuzzing ({args.count}/{args.count} programs matched, seed={args.seed})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
