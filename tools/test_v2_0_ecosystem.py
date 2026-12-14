#!/usr/bin/env python3
"""v2.0 生态验证套件：包管理器 (won add/won.lock/audit-caps)、Arrow C Data Interface、.pyi 存根生成与 WON Bridge v1 (C++/Rust)。"""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import sysconfig
import tempfile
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
    ap = argparse.ArgumentParser(description="Verify WON v2.0 package manager, Arrow C Data, .pyi stub gen, and WON Bridge v1")
    ap.add_argument("--wonc", required=True, help="Path to wonc compiler binary")
    args = ap.parse_args()

    wonc_bin = Path(args.wonc).resolve()
    with tempfile.TemporaryDirectory(prefix="won_v20_eco_") as td:
        tdir = Path(td)
        won_bin = tdir / "won"
        rb = subprocess.run(
            [str(wonc_bin), "build", "--release", "-o", str(won_bin), str(ROOT / "compiler/won/main.won")],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        assert rb.returncode == 0, rb.stdout + rb.stderr
        env = os.environ.copy()
        env["WONC_BIN"] = str(wonc_bin)

        # 1. 原生包管理器: won add + won.lock + won audit-caps
        proj = tdir / "v2_app"
        assert subprocess.run([str(won_bin), "new", str(proj)], cwd=str(ROOT), env=env, capture_output=True).returncode == 0
        r_add = subprocess.run(
            [str(won_bin), "add", "cpp_math", "--version=1.0.0", "--caps=ffi", f"--dir={proj}", "--format=json"],
            cwd=str(ROOT),
            env=env,
            capture_output=True,
            text=True,
        )
        assert r_add.returncode == 0, r_add.stdout + r_add.stderr
        add_data = json.loads(r_add.stdout)
        assert add_data["status"] == "ok" and add_data["package"] == "cpp_math"
        assert (proj / "won.lock").is_file() and "integrity_fnv64" in (proj / "won.lock").read_text(encoding="utf-8")

        r_ok = subprocess.run([str(won_bin), "audit-caps", str(proj), "--format=json"], cwd=str(ROOT), env=env, capture_output=True, text=True)
        assert r_ok.returncode == 0 and json.loads(r_ok.stdout)["compliant"] is True, r_ok.stdout

        # 添加未在 won.toml 声明的 net 能力依赖 -> 必须被 audit-caps 拦截
        subprocess.run(
            [str(won_bin), "add", "rogue_net", "--version=0.1.0", "--caps=net", f"--dir={proj}"],
            cwd=str(ROOT),
            env=env,
            check=True,
            capture_output=True,
        )
        r_vio = subprocess.run([str(won_bin), "audit-caps", str(proj), "--format=json"], cwd=str(ROOT), env=env, capture_output=True, text=True)
        assert r_vio.returncode != 0 and json.loads(r_vio.stdout)["compliant"] is False, r_vio.stdout

        # 2. Apache Arrow C Data Interface 零拷贝导出/聚合验证
        arrow_src = tdir / "test_arrow.won"
        arrow_src.write_text(
            "import std::collections::vec\n"
            "import std::python::arrow\n\n"
            "fn main() -> i64:\n"
            "    var buf = vec::i64buf_new()\n"
            "    for i in 1..=10:\n"
            "        let _ = vec::i64buf_push(&mut buf, i * 10)\n"
            "    var batch = arrow::export_i64buf(&buf)\n"
            "    if not batch.ok or arrow::len(&batch) != 10:\n"
            "        return 1\n"
            "    if arrow::schema_ptr_addr(&batch) == 0 or arrow::array_ptr_addr(&batch) == 0:\n"
            "        return 2\n"
            "    let total = arrow::sum_i64(&batch)\n"
            "    arrow::release(&mut batch)\n"
            "    vec::i64buf_free(&mut buf)\n"
            "    if total != 550:\n"
            "        return 3\n"
            "    println(f\"ARROW_C_DATA_OK: sum={total}\")\n"
            "    return 0\n",
            encoding="utf-8",
        )
        arrow_bin = tdir / "test_arrow"
        ra_b = subprocess.run([str(wonc_bin), "build", "-o", str(arrow_bin), str(arrow_src)], cwd=str(ROOT), capture_output=True, text=True)
        assert ra_b.returncode == 0, ra_b.stdout + ra_b.stderr
        ra_r = subprocess.run([str(arrow_bin)], cwd=str(ROOT), capture_output=True, text=True)
        assert ra_r.returncode == 0 and "ARROW_C_DATA_OK: sum=550" in ra_r.stdout, ra_r.stdout + ra_r.stderr

        # 3. .pyi 类型存根自动生成 -> 编译运行嵌入式 Python 调用
        pyi_file = tdir / "math_stub.pyi"
        pyi_file.write_text("def gcd(a: int, b: int) -> int: ...\ndef comb(n: int, k: int) -> int: ...\n", encoding="utf-8")
        gen_won = tdir / "py_math_gen.won"
        rg = subprocess.run(
            [sys.executable, str(ROOT / "tools/pyi_stub_gen.py"), "--pyi", str(pyi_file), "--module", "math", "--out", str(gen_won)],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        assert rg.returncode == 0, rg.stdout + rg.stderr
        gen_main = tdir / "py_math_main.won"
        gen_main.write_text(
            gen_won.read_text(encoding="utf-8")
            + "\nfn main() -> i32:\n"
            + "    if not cpython::init():\n"
            + "        return 1\n"
            + "    let g = gcd(48, 18)\n"
            + "    let c = comb(10, 3)\n"
            + "    let _ = cpython::finalize()\n"
            + "    if g != 6 or c != 120:\n"
            + "        return 2\n"
            + "    println(f\"PYI_STUB_OK: gcd={g} comb={c}\")\n"
            + "    return 0\n",
            encoding="utf-8",
        )
        pyi_bin = tdir / "py_math_main"
        rp_b = subprocess.run([str(wonc_bin), "build", "-o", str(pyi_bin), str(gen_main)], cwd=str(ROOT), capture_output=True, text=True)
        assert rp_b.returncode == 0, rp_b.stdout + rp_b.stderr
        env_py = os.environ.copy()
        libpy = detect_libpython()
        if libpy:
            env_py["WON_LIBPYTHON"] = libpy
        rp_r = subprocess.run([str(pyi_bin)], cwd=str(ROOT), env=env_py, capture_output=True, text=True)
        assert rp_r.returncode == 0 and "PYI_STUB_OK: gcd=6 comb=120" in rp_r.stdout, rp_r.stdout + rp_r.stderr

        # 4. WON Bridge v1 (C++17 & Rust 原生适配器一致性测试)
        r_br = subprocess.run(
            [sys.executable, str(ROOT / "bridge/verify_bridge.py"), "--wonc", str(wonc_bin)],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
        )
        assert r_br.returncode == 0, r_br.stdout + r_br.stderr

        print("[PASS] v2.0 ecosystem suite (won add/lock/audit-caps, Arrow C Data zero-copy, .pyi stub gen, WON Bridge C++/Rust)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
