#!/usr/bin/env python3
"""
WON 无 Go 黄金测试执行器 (tests/golden/*)

使用自举编译器 wonc 编译并运行 tests/golden 下每个子目录中的 .won 测试程序，
核对退出码为 0 且 stdout 与 expected.stdout 完全一致；可选启用 ASan+UBSan。
"""

from __future__ import annotations

import argparse
import os
import platform
import shutil
import subprocess
import sys
import sysconfig
import tempfile
from pathlib import Path


def detect_libpython() -> str:
    env_val = os.environ.get("WON_LIBPYTHON", "").strip()
    if env_val and Path(env_val).exists():
        return env_val
    libdir = sysconfig.get_config_var("LIBDIR") or ""
    ldlib = sysconfig.get_config_var("LDLIBRARY") or ""
    framework = sysconfig.get_config_var("PYTHONFRAMEWORKPREFIX") or ""
    multiarch = sysconfig.get_config_var("MULTIARCH") or ""
    candidates: list[Path] = []
    if libdir and ldlib:
        candidates.append(Path(libdir) / ldlib)
    if framework and ldlib:
        candidates.append(Path(framework) / ldlib)
    roots = [Path(libdir)] if libdir else []
    if libdir and multiarch:
        roots.append(Path(libdir) / multiarch)
    ver = f"{sys.version_info.major}.{sys.version_info.minor}"
    for root in roots:
        for name in (f"libpython{ver}.so", f"libpython{ver}.so.1.0", f"libpython{ver}.dylib"):
            candidates.append(root / name)
    for c in candidates:
        if c.exists():
            return str(c)
    return ""


def run_cmd(cmd: list[str], cwd: Path, env: dict[str, str] | None = None) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, cwd=str(cwd), env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)


def main() -> int:
    parser = argparse.ArgumentParser(description="Run Go-free WON golden tests under tests/golden/")
    parser.add_argument("--wonc", required=True, help="Path to self-hosted wonc binary")
    parser.add_argument("--asan", action="store_true", help="Recompile emitted C11 with ASan+UBSan")
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent
    wonc = Path(args.wonc).resolve()
    if not wonc.exists():
        print(f"ERROR: wonc binary not found: {wonc}", file=sys.stderr)
        return 2

    golden_root = repo_root / "tests" / "golden"
    suites = sorted(p.parent for p in golden_root.rglob("expected.stdout"))
    if not suites:
        print("ERROR: no golden test suites found under tests/golden/", file=sys.stderr)
        return 1

    cc = shutil.which("clang") or shutil.which("gcc") or shutil.which("cc")
    is_linux = platform.system() == "Linux"
    libpython = detect_libpython()
    base_env = os.environ.copy()
    if libpython and not base_env.get("WON_LIBPYTHON"):
        base_env["WON_LIBPYTHON"] = libpython

    passed = 0
    failed = 0

    with tempfile.TemporaryDirectory(prefix="won_golden_") as td:
        td_path = Path(td)
        for suite in suites:
            rel = suite.relative_to(repo_root).as_posix()
            won_files = sorted(suite.glob("*.won"))
            if not won_files:
                print(f"[FAIL] {rel}: no .won file found", file=sys.stderr)
                failed += 1
                continue
            src = won_files[0]
            expected = (suite / "expected.stdout").read_text(encoding="utf-8")
            out_bin = td_path / src.stem

            b = run_cmd([str(wonc), "build", "--allow-unverified-ownership", "-o", str(out_bin), str(src)], repo_root, base_env)
            if b.returncode != 0:
                print(f"[FAIL] {rel}: wonc build failed:\n{b.stdout}\n{b.stderr}", file=sys.stderr)
                failed += 1
                continue

            run_bin = out_bin
            run_env = base_env.copy()
            if args.asan:
                c_file = Path(f"{out_bin}.won.c")
                asan_bin = td_path / f"{src.stem}_asan"
                cc_cmd = [
                    cc, "-std=c11", "-O1", "-g", "-fsanitize=address,undefined", "-fno-omit-frame-pointer",
                    "-Istd/runtime", str(c_file), "-o", str(asan_bin), "-pthread",
                ]
                if is_linux:
                    cc_cmd.append("-ldl")
                c_proc = run_cmd(cc_cmd, repo_root, base_env)
                if c_proc.returncode != 0:
                    print(f"[FAIL] {rel}: ASan compile failed:\n{c_proc.stderr}", file=sys.stderr)
                    failed += 1
                    continue
                run_bin = asan_bin
                if "phase6_python" in rel:
                    # CPython 内部 pymalloc / immortal 对象在 Py_FinalizeEx 后有意保留内存，
                    # 仅对嵌入式 CPython 测试关闭 LSan，仍保留完整 ASan 越界/UAF 与 UBSan 检测。
                    run_env["ASAN_OPTIONS"] = "detect_leaks=0"

            r = run_cmd([str(run_bin)], repo_root, run_env)
            if r.returncode != 0 or r.stdout != expected:
                print(f"[FAIL] {rel}: rc={r.returncode}", file=sys.stderr)
                if r.stdout != expected:
                    print(f"  expected:\n{expected}\n  got:\n{r.stdout}", file=sys.stderr)
                if r.stderr:
                    print(f"  stderr:\n{r.stderr}", file=sys.stderr)
                failed += 1
            else:
                mode = "ASan+UBSan" if args.asan else "native"
                print(f"[PASS] {rel} ({mode}, {len(expected.splitlines())} assertions)")
                passed += 1

    print(f"GOLDEN SUMMARY: passed={passed} failed={failed}")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
