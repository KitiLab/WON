#!/usr/bin/env python3
"""WON Bridge v1 适配器一致性测试套件 (C++17 & Rust 原生共享库端到端校验)。"""

from __future__ import annotations

import argparse
import json
import os
import platform
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ADAPTERS_DIR = ROOT / "bridge" / "adapters"
REQUIRED_KEYS = {"bridge_version", "name", "version", "language", "abi", "header", "won_wrapper", "capabilities", "ownership"}


def shlib_ext() -> str:
    return ".dylib" if platform.system() == "Darwin" else ".so"


def verify_manifest(path: Path) -> dict:
    data = json.loads(path.read_text(encoding="utf-8"))
    missing = REQUIRED_KEYS - set(data.keys())
    assert not missing, f"{path} missing keys: {missing}"
    assert data["bridge_version"] == "1.0" and data["abi"] == "c11"
    assert (ROOT / data["header"]).is_file(), f"missing header {data['header']}"
    assert (ROOT / data["won_wrapper"]).is_file(), f"missing wrapper {data['won_wrapper']}"
    return data


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify WON Bridge v1 C++ and Rust adapters")
    ap.add_argument("--wonc", required=True, help="Path to wonc compiler binary")
    args = ap.parse_args()

    wonc_bin = Path(args.wonc).resolve()
    manifests = sorted(ADAPTERS_DIR.glob("*/won-bridge.json"))
    assert len(manifests) >= 2, "expected at least cpp_math and rust_hash adapters"
    for m in manifests:
        verify_manifest(m)

    verified: list[str] = []
    with tempfile.TemporaryDirectory(prefix="won_bridge_v2_") as td:
        tdir = Path(td)
        ext = shlib_ext()

        # 1. C++17 原生适配器 (cpp_math)
        cxx = shutil.which("c++") or shutil.which("g++") or shutil.which("clang++")
        if cxx:
            cpp_lib = tdir / f"libwon_bridge_cpp_math{ext}"
            subprocess.run(
                [cxx, "-std=c++17", "-O2", "-shared", "-fPIC", str(ADAPTERS_DIR / "cpp_math" / "vec_ops.cpp"), "-o", str(cpp_lib)],
                check=True,
                capture_output=True,
            )
            cpp_consumer = tdir / "test_cpp_bridge.won"
            cpp_consumer.write_text(
                "import std::collections::vec\n"
                "import bridge::adapters::cpp_math::cpp_math\n\n"
                "fn main() -> i64:\n"
                "    let ws = cpp_math::weighted_sum(10)\n"
                "    var a = vec::i64buf_new()\n"
                "    var b = vec::i64buf_new()\n"
                "    let _ = vec::i64buf_push(&mut a, 2)\n"
                "    let _ = vec::i64buf_push(&mut a, 3)\n"
                "    let _ = vec::i64buf_push(&mut a, 4)\n"
                "    let _ = vec::i64buf_push(&mut b, 10)\n"
                "    let _ = vec::i64buf_push(&mut b, 20)\n"
                "    let _ = vec::i64buf_push(&mut b, 30)\n"
                "    let dp = cpp_math::dot_product(&a, &b)\n"
                "    vec::i64buf_free(&mut a)\n"
                "    vec::i64buf_free(&mut b)\n"
                "    if ws != 385 or dp != 200:\n"
                "        return 1\n"
                "    println(f\"BRIDGE_CPP_OK: ws={ws} dp={dp}\")\n"
                "    return 0\n",
                encoding="utf-8",
            )
            cpp_bin = tdir / "test_cpp_bridge"
            rb = subprocess.run([str(wonc_bin), "build", "-o", str(cpp_bin), str(cpp_consumer)], cwd=str(ROOT), capture_output=True, text=True)
            assert rb.returncode == 0, rb.stdout + rb.stderr
            env = os.environ.copy()
            env["WON_BRIDGE_CPP_LIB"] = str(cpp_lib)
            rr = subprocess.run([str(cpp_bin)], cwd=str(ROOT), env=env, capture_output=True, text=True)
            assert rr.returncode == 0 and "BRIDGE_CPP_OK: ws=385 dp=200" in rr.stdout, rr.stdout + rr.stderr
            verified.append("cpp_math(c++17)")

        # 2. Rust 原生适配器 (rust_hash)
        rustc = shutil.which("rustc")
        if rustc:
            rs_lib = tdir / f"libwon_bridge_rust_hash{ext}"
            subprocess.run(
                [rustc, "--crate-type=cdylib", "-O", str(ADAPTERS_DIR / "rust_hash" / "lib.rs"), "-o", str(rs_lib)],
                check=True,
                capture_output=True,
            )
            rs_consumer = tdir / "test_rust_bridge.won"
            rs_consumer.write_text(
                "import bridge::adapters::rust_hash::rust_hash\n\n"
                "fn main() -> i64:\n"
                "    let h = rust_hash::fnv1a64(\"WON_V2_BRIDGE\")\n"
                "    if h == 0:\n"
                "        return 1\n"
                "    println(f\"BRIDGE_RUST_OK: fnv1a64={h}\")\n"
                "    return 0\n",
                encoding="utf-8",
            )
            rs_bin = tdir / "test_rust_bridge"
            rb = subprocess.run([str(wonc_bin), "build", "-o", str(rs_bin), str(rs_consumer)], cwd=str(ROOT), capture_output=True, text=True)
            assert rb.returncode == 0, rb.stdout + rb.stderr
            env = os.environ.copy()
            env["WON_BRIDGE_RUST_LIB"] = str(rs_lib)
            rr = subprocess.run([str(rs_bin)], cwd=str(ROOT), env=env, capture_output=True, text=True)
            assert rr.returncode == 0 and "BRIDGE_RUST_OK:" in rr.stdout, rr.stdout + rr.stderr
            verified.append("rust_hash(rustc)")
        else:
            verified.append("rust_hash(manifest-only:rustc-not-installed)")

    print(f"[PASS] WON Bridge v1 conformance ({', '.join(verified)})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
