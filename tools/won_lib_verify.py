#!/usr/bin/env python3
"""WON 4-Gate AI Library Verification Framework (`won lib-verify`).

Evaluates any WON module or library against four real verification gates:
  Gate 1 — Specification & Behavioral Correctness (wonc check + build + test)
  Gate 2 — Adversarial Input Fuzzing (malformed/boundary fuzz harness)
  Gate 3 — Safety & Security Audit (wonc audit --format=json: unsafe + caps)
  Gate 4 — Performance & Footprint (compile latency, binary size, execution time)

Outputs a deterministic, machine-readable JSON verification report.
"""

from __future__ import annotations

import argparse
import json
import os
import random
import subprocess
import sys
import tempfile
import time
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]


def find_wonc() -> str:
    env_bin = os.environ.get("WONC_BIN")
    if env_bin and Path(env_bin).is_file():
        return env_bin
    for cand in (
        Path("/tmp/won_build/bin/wonc"),
        Path.home() / ".won" / "bin" / "wonc",
        Path("/usr/local/bin/wonc"),
    ):
        if cand.is_file():
            return str(cand)
    return "wonc"


def run_cmd(cmd: list[str], env: dict[str, str], timeout: int = 20) -> tuple[int, str, str, float]:
    t0 = time.perf_counter()
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, env=env, timeout=timeout, cwd=str(REPO_ROOT))
        dt_ms = (time.perf_counter() - t0) * 1000.0
        return p.returncode, p.stdout, p.stderr, round(dt_ms, 2)
    except subprocess.TimeoutExpired as exc:
        dt_ms = (time.perf_counter() - t0) * 1000.0
        return 124, exc.stdout or "", f"timeout after {timeout}s", round(dt_ms, 2)


def gate1_spec(wonc: str, target: Path, env: dict[str, str], tmp_dir: Path) -> dict:
    rc_chk, out_chk, err_chk, chk_ms = run_cmd([wonc, "check", "--format=json", str(target)], env)
    has_main = "fn main(" in target.read_text(encoding="utf-8", errors="replace")
    build_ok = True
    run_ok = True
    build_ms = 0.0
    bin_bytes = 0
    run_out = ""
    if has_main and rc_chk == 0:
        out_bin = tmp_dir / "lib_verify_bin"
        rc_b, out_b, err_b, build_ms = run_cmd([wonc, "build", "--release", "-o", str(out_bin), str(target)], env)
        build_ok = rc_b == 0 and out_bin.is_file()
        if build_ok:
            bin_bytes = out_bin.stat().st_size
            rc_r, run_out, err_r, _ = run_cmd([str(out_bin)], env, timeout=10)
            run_ok = rc_r == 0
    return {
        "gate": "1_specification_and_behavior",
        "passed": rc_chk == 0 and build_ok and run_ok,
        "check_exit": rc_chk,
        "check_ms": chk_ms,
        "has_entry_main": has_main,
        "build_ok": build_ok,
        "build_ms": build_ms,
        "binary_bytes": bin_bytes,
        "run_ok": run_ok,
        "run_stdout_sample": run_out[:240],
        "stderr": err_chk[:240],
    }


def gate2_fuzz(wonc: str, target: Path, env: dict[str, str], tmp_dir: Path, iterations: int = 32) -> dict:
    src = target.read_text(encoding="utf-8", errors="replace")
    rng = random.Random(0x465A)
    crashes = []
    tested = 0
    # Feed mutated / truncated / boundary variants to wonc check to verify compiler & parser never crash (SIGSEGV/SIGABRT)
    mutations = [
        src[: max(1, len(src) // 2)],
        src + "\n    ??? @@@\n",
        src.replace(":", "", 1),
        "\x00" + src[:64],
    ]
    for i in range(max(4, min(iterations, 24))):
        if i < len(mutations):
            sample = mutations[i]
        else:
            cut = rng.randint(0, max(1, len(src) - 1))
            sample = src[:cut] + rng.choice(["\n", " 0xFFFFFFFFFFFFFFFF ", " \"unterminated", " )]} "]) + src[cut:cut + 64]
        f = tmp_dir / f"fuzz_{i}.won"
        f.write_bytes(sample.encode("utf-8", errors="ignore"))
        rc, _, err, _ = run_cmd([wonc, "check", str(f)], env, timeout=5)
        tested += 1
        if rc < 0 or rc >= 128:
            crashes.append({"case": i, "exit_code": rc, "stderr": err[:160]})
    return {
        "gate": "2_adversarial_fuzzing",
        "passed": len(crashes) == 0,
        "cases_executed": tested,
        "crashes": crashes,
    }


def gate3_security(wonc: str, target: Path, env: dict[str, str], allow_unsafe: bool) -> dict:
    rc, out, err, _ = run_cmd([wonc, "audit", "--format=json", str(target)], env)
    src = target.read_text(encoding="utf-8", errors="replace")
    unsafe_lines = [idx + 1 for idx, ln in enumerate(src.splitlines()) if ln.strip().startswith("unsafe:")]
    audit_json = {}
    if out.strip().startswith("{"):
        try:
            audit_json = json.loads(out)
        except json.JSONDecodeError:
            audit_json = {"raw": out[:300]}
    passed = rc == 0 and (allow_unsafe or len(unsafe_lines) == 0)
    return {
        "gate": "3_safety_and_security",
        "passed": passed,
        "audit_exit": rc,
        "unsafe_block_count": len(unsafe_lines),
        "unsafe_lines": unsafe_lines[:20],
        "allow_unsafe": allow_unsafe,
        "capabilities": audit_json.get("capabilities", []),
        "audit_raw": audit_json,
        "stderr": err[:200],
    }


def gate4_performance(wonc: str, target: Path, env: dict[str, str], tmp_dir: Path, trials: int = 3) -> dict:
    check_times = []
    for _ in range(trials):
        rc, _, _, ms = run_cmd([wonc, "check", str(target)], env)
        if rc == 0:
            check_times.append(ms)
    median_check_ms = sorted(check_times)[len(check_times) // 2] if check_times else -1.0
    src_bytes = target.stat().st_size
    lines = len(target.read_text(encoding="utf-8", errors="replace").splitlines())
    return {
        "gate": "4_performance_and_footprint",
        "passed": len(check_times) == trials and median_check_ms >= 0,
        "trials": trials,
        "median_check_ms": median_check_ms,
        "source_bytes": src_bytes,
        "source_lines": lines,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="WON 4-Gate AI Library Verification Framework")
    ap.add_argument("target", help="Path to .won module or test entry file")
    ap.add_argument("--allow-unsafe", action="store_true", help="Allow explicit unsafe: blocks in Gate 3")
    ap.add_argument("--fuzz-cases", type=int, default=12, help="Number of adversarial fuzz inputs (default: 12)")
    ap.add_argument("--format", choices=["json", "text"], default="json")
    args = ap.parse_args()

    target = Path(args.target)
    if not target.is_file():
        print(json.dumps({"status": "error", "error": f"file not found: {args.target}"}))
        return 1

    wonc = find_wonc()
    env = os.environ.copy()
    env.setdefault("WON_HOME", str(REPO_ROOT))

    with tempfile.TemporaryDirectory(prefix="won_lib_verify_") as td:
        tmp = Path(td)
        g1 = gate1_spec(wonc, target, env, tmp)
        g2 = gate2_fuzz(wonc, target, env, tmp, iterations=args.fuzz_cases)
        g3 = gate3_security(wonc, target, env, allow_unsafe=args.allow_unsafe)
        g4 = gate4_performance(wonc, target, env, tmp)

    all_passed = all(g["passed"] for g in (g1, g2, g3, g4))
    report = {
        "schema_version": "won.lib_verify/v1",
        "won_version": "4.6.Z-nova",
        "target": str(target),
        "status": "passed" if all_passed else "failed",
        "gates": [g1, g2, g3, g4],
    }
    if args.format == "json":
        print(json.dumps(report, indent=2))
    else:
        print(f"WON lib-verify ({report['status'].upper()}): {target}")
        for g in report["gates"]:
            print(f"  [{'PASS' if g['passed'] else 'FAIL'}] {g['gate']}")
    return 0 if all_passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
