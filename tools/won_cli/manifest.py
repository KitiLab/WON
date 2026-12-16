"""Manifest (`won.toml`), host target detection, and `wonc` discovery."""

from __future__ import annotations

import os
import platform
import shutil
import sys
from pathlib import Path
from typing import Any

try:
    import tomllib  # Python 3.11+
except ModuleNotFoundError:  # pragma: no cover
    tomllib = None  # type: ignore[assignment]

TOOL_VERSION = "1.0.0"
SCHEMA_VERSION = "won.cli/v1"


def repo_root() -> Path:
    return Path(__file__).resolve().parent.parent.parent


def host_target() -> str:
    sys_name = platform.system().lower()
    mach = platform.machine().lower()
    if sys_name == "darwin":
        if mach in ("arm64", "aarch64"):
            return "macos-arm64"
        return "macos-x86_64"
    if mach in ("arm64", "aarch64"):
        return "linux-arm64-gnu"
    return "linux-x86_64-gnu"


def host_cc() -> str:
    env_cc = os.environ.get("CC", "").strip()
    if env_cc:
        return env_cc
    if platform.system().lower() == "darwin":
        return shutil.which("clang") or "clang"
    return shutil.which("gcc") or shutil.which("clang") or "gcc"


def find_wonc() -> Path | None:
    env = os.environ.get("WONC_BIN", "").strip()
    candidates = []
    if env:
        candidates.append(Path(env))
    candidates.extend([
        repo_root() / "dist" / "bin" / "wonc",
        repo_root() / "target" / "wonc",
    ])
    which_wonc = shutil.which("wonc")
    if which_wonc:
        candidates.append(Path(which_wonc))
    for cand in candidates:
        if cand.exists() and os.access(cand, os.X_OK):
            return cand
    return None


def _fallback_toml_parse(text: str) -> dict[str, Any]:
    """Minimal key=value TOML parser fallback when tomllib is absent."""
    data: dict[str, Any] = {}
    cur: dict[str, Any] = data
    for raw in text.splitlines():
        line = raw.split("#", 1)[0].strip()
        if not line:
            continue
        if line.startswith("[") and line.endswith("]"):
            sec = line[1:-1].strip()
            cur = data.setdefault(sec, {})
            continue
        if "=" in line:
            k, v = [p.strip() for p in line.split("=", 1)]
            if v.startswith('"') and v.endswith('"'):
                cur[k] = v[1:-1]
            elif v.startswith("[") and v.endswith("]"):
                inner = v[1:-1].strip()
                cur[k] = [x.strip().strip('"') for x in inner.split(",") if x.strip()] if inner else []
            elif v in ("true", "false"):
                cur[k] = v == "true"
            else:
                cur[k] = v
    return data


def load_manifest(project_dir: Path) -> dict[str, Any]:
    path = project_dir / "won.toml"
    if not path.exists():
        return {}
    raw = path.read_text(encoding="utf-8")
    if tomllib is not None:
        return tomllib.loads(raw)
    return _fallback_toml_parse(raw)


def render_manifest(name: str, template: str, deps: dict[str, str] | None = None, native_libs: list[str] | None = None) -> str:
    deps = deps or {}
    native_libs = native_libs or []
    libs_str = ", ".join(f'"{lib}"' for lib in native_libs)
    lines = [
        "[package]",
        f'name = "{name}"',
        'version = "0.1.0"',
        'won_compat = ">=1.0.0"',
        f'entry = "src/main.won"',
        f'template = "{template}"',
        "",
        "[build]",
        'module_roots = ["src", "tests"]',
        f"native_libs = [{libs_str}]",
        'targets = ["linux-x86_64-gnu", "linux-arm64-gnu", "macos-x86_64", "macos-arm64"]',
        "",
        "[test]",
        'dir = "tests"',
        "",
        "[dependencies]",
    ]
    for k, v in sorted(deps.items()):
        lines.append(f'{k} = "{v}"')
    return "\n".join(lines) + "\n"
