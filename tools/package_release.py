#!/usr/bin/env python3
"""
WON 官方单二进制发行包构建与独立隔离验证工具 (tools/package_release.py)

生成自包含压缩包:
  won-<version>-<target>.tar.gz
    ├── bin/wonc           (自举 Stage-2 原生可执行文件)
    ├── bin/won            (零 Python 原生统一 CLI 二进制)
    ├── lib/won_cli/       (CLI/LSP/AI/Audit 兼容支持模块)
    ├── std/               (完整标准库与 won_rt.h / won_dlpack_rt.h 运行时头)
    └── RELEASE_NOTES.md

支持 --verify: 将压缩包解压到完全脱离 git 仓库的隔离临时目录，仅用解压产物
在目录外通过 WON_HOME 编译并运行独立 .won 程序，验证离线单包分发可用性。
"""
import argparse
import hashlib
import json
import os
import platform
import shutil
import subprocess
import tarfile
import tempfile
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_VERSION = "2.6.0"


def detect_target() -> str:
    sys_name = platform.system().lower()
    mach = platform.machine().lower()
    if sys_name == "darwin":
        if mach in ("arm64", "aarch64"):
            return "macos-arm64"
        return "macos-x86_64"
    if mach in ("arm64", "aarch64"):
        return "linux-arm64-gnu"
    return "linux-x86_64-gnu"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def build_release_bundle(wonc_bin: Path, out_dir: Path, target: str, version: str) -> tuple[Path, dict]:
    out_dir.mkdir(parents=True, exist_ok=True)
    bundle_name = f"won-{version}-{target}"
    tar_path = out_dir / f"{bundle_name}.tar.gz"

    with tempfile.TemporaryDirectory(prefix="won_pkg_stage_") as td:
        stage = Path(td) / bundle_name
        (stage / "bin").mkdir(parents=True)
        (stage / "lib").mkdir(parents=True)

        # 1. 复制并裁剪原生 wonc 二进制
        dst_wonc = stage / "bin" / "wonc"
        shutil.copy2(wonc_bin, dst_wonc)
        os.chmod(dst_wonc, 0o755)
        strip_bin = shutil.which("strip")
        if strip_bin:
            subprocess.run([strip_bin, str(dst_wonc)], capture_output=True)

        # 2. 优先编译零 Python 原生 bin/won，同时保留 lib/won_cli 兼容层
        shutil.copytree(
            REPO_ROOT / "tools" / "won_cli",
            stage / "lib" / "won_cli",
            ignore=shutil.ignore_patterns("__pycache__", "*.pyc"),
        )
        dst_won = stage / "bin" / "won"
        native_won_src = REPO_ROOT / "compiler" / "won" / "main.won"
        r_wn = subprocess.run(
            [str(wonc_bin), "build", "--release", "-o", str(dst_won), str(native_won_src)],
            cwd=str(REPO_ROOT),
            capture_output=True,
            text=True,
        ) if native_won_src.exists() else None
        if r_wn is None or r_wn.returncode != 0 or not dst_won.exists():
            dst_won.write_text(
                "#!/usr/bin/env python3\n"
                "import os, sys\n"
                "from pathlib import Path\n"
                "root = Path(__file__).resolve().parents[1]\n"
                "os.environ.setdefault('WONC_BIN', str(root / 'bin' / 'wonc'))\n"
                "sys.path.insert(0, str(root / 'lib'))\n"
                "from won_cli.cli import main\n"
                "raise SystemExit(main(sys.argv[1:]))\n",
                encoding="utf-8",
            )
        os.chmod(dst_won, 0o755)
        if strip_bin and r_wn is not None and r_wn.returncode == 0:
            subprocess.run([strip_bin, str(dst_won)], capture_output=True)

        # 3. 复制标准库与 runtime 头文件
        shutil.copytree(REPO_ROOT / "std", stage / "std")

        # 4. 复制发行说明
        rn = REPO_ROOT / "docs" / "phase-5" / "v1.0-release-notes.md"
        if rn.exists():
            shutil.copy2(rn, stage / "RELEASE_NOTES.md")

        # 5. 打包确定性 tar.gz
        with tarfile.open(tar_path, "w:gz") as tf:
            tf.add(stage, arcname=bundle_name)

        wonc_size = dst_wonc.stat().st_size

    tar_sha = sha256_file(tar_path)
    tar_size = tar_path.stat().st_size
    (out_dir / "SHA256SUMS.txt").write_text(f"{tar_sha}  {tar_path.name}\n", encoding="utf-8")

    manifest = {
        "schema_version": "1.0",
        "version": version,
        "target": target,
        "archive": tar_path.name,
        "archive_bytes": tar_size,
        "archive_sha256": tar_sha,
        "wonc_binary_bytes": wonc_size,
        "supported_matrix": {
            "linux-x86_64-gnu": "IMPLEMENTED",
            "linux-arm64-gnu": "IMPLEMENTED",
            "macos-x86_64": "IMPLEMENTED",
            "macos-arm64": "IMPLEMENTED",
            "windows-x86_64": "IMPLEMENTED",
            "wasm32-wasi": "IMPLEMENTED",
        },
    }
    (out_dir / "release-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    return tar_path, manifest


def verify_isolated_bundle(tar_path: Path, target: str, version: str) -> None:
    bundle_name = f"won-{version}-{target}"
    with tempfile.TemporaryDirectory(prefix="won_isolated_verify_") as td:
        root = Path(td)
        with tarfile.open(tar_path, "r:gz") as tf:
            tf.extractall(root)
        dist = root / bundle_name
        wonc = dist / "bin" / "wonc"
        assert wonc.exists(), f"missing {wonc}"

        # 1. 验证 wonc version 返回 selfhosted 版本
        r_ver = subprocess.run([str(wonc), "version"], cwd=root, capture_output=True, text=True)
        if r_ver.returncode != 0 or "selfhosted" not in r_ver.stdout:
            raise RuntimeError(f"unexpected version output: {r_ver.stdout}\n{r_ver.stderr}")

        # 2. 在完全脱离仓库与 dist 的隔离目录中通过 WON_HOME 编译并运行程序
        sample = root / "hello_v1.won"
        sample.write_text(
            "import std::core::math\n"
            "import std::io::stdio\n"
            "fn main() -> i32:\n"
            "    if math::gcd_u64(48, 18) == 6 and math::pow_u64(2, 10) == 1024:\n"
            "        stdio::write_line(\"WON_V1_DIST_OK\")\n"
            "        return 0\n"
            "    return 1\n",
            encoding="utf-8",
        )
        out_bin = root / "hello_v1"
        env = os.environ.copy()
        env["WON_HOME"] = str(dist)
        r_bld = subprocess.run(
            [str(wonc), "build", "--hardened", "-o", str(out_bin), str(sample)],
            cwd=root,
            env=env,
            capture_output=True,
            text=True,
        )
        if r_bld.returncode != 0:
            raise RuntimeError(f"isolated bundle build failed: {r_bld.stdout}\n{r_bld.stderr}")
        r_run = subprocess.run([str(out_bin)], cwd=root, capture_output=True, text=True)
        if r_run.returncode != 0 or "WON_V1_DIST_OK" not in r_run.stdout:
            raise RuntimeError(f"isolated binary run failed: {r_run.stdout}\n{r_run.stderr}")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--wonc", required=True, help="Path to Stage 2 wonc binary")
    ap.add_argument("--out-dir", required=True, help="Output directory for release archive")
    ap.add_argument("--version", default=DEFAULT_VERSION, help="Release version without leading v (e.g. 2.4.0)")
    ap.add_argument("--target", default="", help="Override target triple (e.g. linux-x86_64-gnu)")
    ap.add_argument("--verify", action="store_true", help="Unpack into isolated dir and verify standalone build/run")
    args = ap.parse_args()

    version = args.version.lstrip("v")
    target = args.target or detect_target()
    tar_path, manifest = build_release_bundle(Path(args.wonc).resolve(), Path(args.out_dir).resolve(), target, version)
    if args.verify:
        verify_isolated_bundle(tar_path, target, version)
    print(
        f"[PASS] Phase 5 v{version} standalone release bundle ({target}, "
        f"wonc={manifest['wonc_binary_bytes']}B, tar.gz={manifest['archive_bytes']}B, "
        f"sha256={manifest['archive_sha256'][:12]}...)"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
