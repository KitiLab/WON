#!/usr/bin/env python3
"""v1.5 验证套件：一键安装脚本 install.sh、won audit-deps 依赖审计、3 个旗舰示例与 7 语言基准快速校验。"""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import sysconfig
import tempfile
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def detect_libpython() -> str | None:
    configured = os.environ.get("WON_LIBPYTHON", "").strip()
    if configured and Path(configured).exists():
        return configured
    libdir = sysconfig.get_config_var("LIBDIR") or ""
    ldlib = sysconfig.get_config_var("LDLIBRARY") or ""
    fw = sysconfig.get_config_var("PYTHONFRAMEWORKPREFIX") or ""
    multiarch = sysconfig.get_config_var("MULTIARCH") or ""
    ver = f"{sys.version_info.major}.{sys.version_info.minor}"
    cands: list[Path] = []
    if libdir and ldlib:
        cands.append(Path(libdir) / ldlib)
    if fw and ldlib:
        cands.append(Path(fw) / ldlib)
    roots = [Path(libdir)] if libdir else []
    if libdir and multiarch:
        roots.append(Path(libdir) / multiarch)
    for root in roots:
        for n in (f"libpython{ver}.so", f"libpython{ver}.so.1.0", f"libpython{ver}.dylib"):
            cands.append(root / n)
    for c in cands:
        if c.exists():
            return str(c)
    return None


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify WON v1.5 installer, audit-deps, 3 flagship showcases, and 7-lang benchmarks")
    ap.add_argument("--wonc", required=True, help="Path to wonc compiler binary")
    args = ap.parse_args()

    wonc_bin = Path(args.wonc).resolve()
    with tempfile.TemporaryDirectory(prefix="won_v15_verify_") as td:
        tdir = Path(td)

        # 1. 一键安装脚本 install.sh (< 30s)
        prefix = tdir / "installed_won"
        t0 = time.perf_counter()
        ri = subprocess.run(
            ["sh", str(ROOT / "install.sh"), "--from-source", str(ROOT), "--prefix", str(prefix), "--verify"],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        elapsed_s = time.perf_counter() - t0
        assert ri.returncode == 0, f"install.sh failed:\n{ri.stdout}\n{ri.stderr}"
        inst_won = prefix / "bin" / "won"
        inst_wonc = prefix / "bin" / "wonc"
        assert inst_won.is_file() and inst_wonc.is_file()

        # 2. won audit-deps 静态/动态依赖审计
        env = os.environ.copy()
        env["WONC_BIN"] = str(inst_wonc)
        ra = subprocess.run(
            [str(inst_won), "audit-deps", str(inst_won), "--format=json"],
            cwd=str(ROOT),
            env=env,
            capture_output=True,
            text=True,
        )
        assert ra.returncode == 0, f"audit-deps failed:\n{ra.stdout}\n{ra.stderr}"
        aud = json.loads(ra.stdout)
        assert aud["status"] == "ok" and aud["binary_bytes"] > 0 and aud["dep_lines"] >= 1, aud

        # 3. 3 个旗舰示例全部编译并端到端运行
        s1_bin = tdir / "showcase1"
        r1b = subprocess.run([str(wonc_bin), "build", "-o", str(s1_bin), str(ROOT / "examples/v1_5_showcases/01_http_sqlite_service/main.won")], cwd=str(ROOT), capture_output=True, text=True)
        assert r1b.returncode == 0, r1b.stdout + r1b.stderr
        r1r = subprocess.run([str(s1_bin)], cwd=str(ROOT), capture_output=True, text=True)
        assert r1r.returncode == 0 and "SHOWCASE_1_HTTP_SQLITE_OK" in r1r.stdout, r1r.stdout + r1r.stderr

        s2_bin = tdir / "showcase2"
        r2b = subprocess.run([str(wonc_bin), "build", "--hardened", "-o", str(s2_bin), str(ROOT / "examples/v1_5_showcases/02_sandboxed_ai_tool_runner/main.won")], cwd=str(ROOT), capture_output=True, text=True)
        assert r2b.returncode == 0, r2b.stdout + r2b.stderr
        r2r = subprocess.run([str(s2_bin)], cwd=str(ROOT), capture_output=True, text=True)
        assert r2r.returncode == 0 and "SHOWCASE_2_SANDBOX_AI_RUNNER_OK" in r2r.stdout, r2r.stdout + r2r.stderr

        s3_bin = tdir / "showcase3"
        r3b = subprocess.run([str(wonc_bin), "build", "-o", str(s3_bin), str(ROOT / "examples/v1_5_showcases/03_won_python_zerocopy_pipeline/main.won")], cwd=str(ROOT), capture_output=True, text=True)
        assert r3b.returncode == 0, r3b.stdout + r3b.stderr
        env3 = os.environ.copy()
        libpy = detect_libpython()
        if libpy:
            env3["WON_LIBPYTHON"] = libpy
        r3r = subprocess.run([str(s3_bin)], cwd=str(ROOT), env=env3, capture_output=True, text=True)
        assert r3r.returncode == 0 and "SHOWCASE_3_WON_PYTHON_ZEROCOPY_OK" in r3r.stdout, r3r.stdout + r3r.stderr

        # 4. 7 语言基准套件快速回归验证
        rb = subprocess.run(
            [sys.executable, str(ROOT / "benchmarks/v1_5_suite/run_benchmarks.py"), "--wonc", str(wonc_bin), "--quick"],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        assert rb.returncode == 0 and "| **WON** | `MEASURED`" in rb.stdout, rb.stdout + rb.stderr

        print(f"[PASS] v1.5 release suite (install.sh={elapsed_s:.1f}s, audit-deps={aud['inspector']}/{aud['dep_lines']}L, 3/3 flagship showcases, 7-lang bench)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
