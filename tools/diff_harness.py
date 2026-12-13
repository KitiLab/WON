#!/usr/bin/env python3
"""
WON 差分测试框架 (WP2 — wonc0 参考编译器 vs 自举编译器 wonc)

在 tests/language-spec/valid、tests/language-spec/invalid 以及 examples/ 下的全部 .won 文件上，
对比 wonc0（Go 参考实现）与 wonc（WON 自举实现）的：
  1. 退出码 (exit code)
  2. 诊断码 (WON-XXX-NNN) 与位置 (line:col)
  3. 生成的 C11 源码 (build -emit-c / .won.c)

支持 --baseline 作为回归门禁（允许已知差距，零新增退化即返回 0），
以及 --strict（零差距门禁，用于最终去 Go 验收）。
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from dataclasses import dataclass, asdict
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple


# 匹配诊断码 WON-XXX-NNN
DIAG_CODE_RE = re.compile(r"WON-[A-Z]{3}-\d{3}")


@dataclass
class CheckResult:
    exit_code: int
    codes: List[str]
    locations: List[str]
    raw_stderr: str = ""
    raw_stdout: str = ""


@dataclass
class BuildResult:
    exit_code: int
    c_emitted: bool
    c_sha256: str
    c_bytes: int


@dataclass
class FileDiff:
    path: str
    category: str
    wonc0_check: CheckResult
    wonc_check: CheckResult
    wonc0_build: Optional[BuildResult]
    wonc_build: Optional[BuildResult]
    exit_match: bool
    code_match: bool
    loc_match: bool
    c11_status: str  # "IDENTICAL", "DIFF", "N/A", "BUILD_MISMATCH"
    overall: str     # "MATCH" | "MISMATCH"
    mismatch_reasons: List[str]


def run_cmd(cmd: List[str], cwd: Path, timeout: int = 30) -> subprocess.CompletedProcess[str]:
    """执行外部命令并捕获 stdout/stderr。"""
    try:
        return subprocess.run(
            cmd,
            cwd=str(cwd),
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            errors="replace",
            timeout=timeout,
        )
    except subprocess.TimeoutExpired:
        return subprocess.CompletedProcess(cmd, 124, "", "TIMEOUT")


def parse_wonc0_check(proc: subprocess.CompletedProcess[str]) -> CheckResult:
    """解析 wonc0 check --format=json 的输出。"""
    codes: List[str] = []
    locs: List[str] = []
    combined = (proc.stdout or "") + "\n" + (proc.stderr or "")
    try:
        data = json.loads(proc.stdout)
        diags = data.get("diagnostics") or []
        for d in diags:
            code = str(d.get("code") or "")
            if code:
                codes.append(code)
            span = d.get("span") or {}
            start = span.get("start") or {}
            line = start.get("line", 0)
            col = start.get("column", 0)
            locs.append(f"{line}:{col}")
    except Exception:
        # 回退到正则提取诊断码
        codes = DIAG_CODE_RE.findall(combined)
    return CheckResult(
        exit_code=proc.returncode,
        codes=codes,
        locations=locs,
        raw_stderr=(proc.stderr or "")[:200],
        raw_stdout=(proc.stdout or "")[:200],
    )


def parse_wonc_check(proc: subprocess.CompletedProcess[str]) -> CheckResult:
    """解析自举编译器 wonc check --format=json 的输出。"""
    codes: List[str] = []
    locs: List[str] = []
    combined = (proc.stdout or "") + "\n" + (proc.stderr or "")
    try:
        data = json.loads(proc.stdout)
        first_code = str(data.get("first_code") or "")
        err_count = int(data.get("error_count") or 0)
        first_line = int(data.get("first_line") or 0)
        first_col = int(data.get("first_col") or 0)
        if first_code:
            codes.append(first_code)
        if err_count > 0 or first_line > 0 or first_col > 0:
            locs.append(f"{first_line}:{first_col}")
    except Exception:
        codes = DIAG_CODE_RE.findall(combined)
    return CheckResult(
        exit_code=proc.returncode,
        codes=codes,
        locations=locs,
        raw_stderr=(proc.stderr or "")[:200],
        raw_stdout=(proc.stdout or "")[:200],
    )


def sha256_file(path: Path) -> Tuple[str, int]:
    """计算文件 SHA-256 与字节大小。"""
    data = path.read_bytes()
    return hashlib.sha256(data).hexdigest(), len(data)


def run_wonc0_build(wonc0: Path, src: Path, tmp_dir: Path, repo_root: Path) -> BuildResult:
    """运行 wonc0 build -emit-c -no-cache 并收集生成的 C11 文件。"""
    out_bin = tmp_dir / "out0"
    proc = run_cmd(
        [str(wonc0), "build", "-emit-c", "-no-cache", "-o", str(out_bin), str(src)],
        cwd=repo_root,
        timeout=30,
    )
    for cand in (Path(f"{out_bin}.won.c"), tmp_dir / f"{src.stem}.won.c", repo_root / f"{src.stem}.won.c"):
        if cand.exists():
            digest, size = sha256_file(cand)
            if cand.parent == repo_root:
                try:
                    cand.unlink()
                except OSError:
                    pass
            return BuildResult(proc.returncode, True, digest, size)
    return BuildResult(proc.returncode, False, "", 0)


def run_wonc_build(wonc: Path, src: Path, tmp_dir: Path, repo_root: Path) -> BuildResult:
    """运行 wonc build --allow-unverified-ownership 并收集生成的 C11 文件。"""
    out_bin = tmp_dir / "out1"
    # wonc 在读取 std/runtime 头文件时依赖仓库根目录
    proc = run_cmd(
        [str(wonc), "build", "--allow-unverified-ownership", "-o", str(out_bin), str(src)],
        cwd=repo_root,
        timeout=30,
    )
    c_file = Path(f"{out_bin}.won.c")
    if c_file.exists():
        digest, size = sha256_file(c_file)
        return BuildResult(proc.returncode, True, digest, size)
    return BuildResult(proc.returncode, False, "", 0)


def bootstrap_wonc(wonc0: Path, repo_root: Path, tmp_dir: Path) -> Path:
    """通过 wonc0 -> wonc1 -> wonc2 自动构建自举编译器。"""
    main_won = repo_root / "compiler" / "wonc" / "main.won"
    wonc1 = tmp_dir / "wonc1"
    wonc2 = tmp_dir / "wonc2"
    p1 = run_cmd([str(wonc0), "build", "-no-cache", "-o", str(wonc1), str(main_won)], cwd=repo_root, timeout=120)
    if p1.returncode != 0:
        raise RuntimeError(f"Stage-1 bootstrap failed:\n{p1.stdout}\n{p1.stderr}")
    p2 = run_cmd(
        [str(wonc1), "build", "--allow-unverified-ownership", "-o", str(wonc2), str(main_won)],
        cwd=repo_root,
        timeout=120,
    )
    if p2.returncode != 0:
        raise RuntimeError(f"Stage-2 bootstrap failed:\n{p2.stdout}\n{p2.stderr}")
    return wonc2


def collect_target_files(repo_root: Path) -> List[Tuple[str, Path]]:
    """收集 tests/language-spec/valid、invalid 以及 examples/ 下的全部 .won 文件。"""
    groups = [
        ("valid", repo_root / "tests" / "language-spec" / "valid"),
        ("invalid", repo_root / "tests" / "language-spec" / "invalid"),
        ("examples", repo_root / "examples"),
    ]
    results: List[Tuple[str, Path]] = []
    for cat, base in groups:
        if not base.exists():
            continue
        for p in sorted(base.rglob("*.won")):
            results.append((cat, p))
    return results


def compare_file(
    repo_root: Path,
    wonc0: Path,
    wonc: Path,
    category: str,
    src: Path,
    check_c11: bool,
) -> FileDiff:
    """对单个 .won 文件执行 wonc0 vs wonc 差分对比。"""
    rel_path = src.relative_to(repo_root).as_posix()
    p0 = run_cmd([str(wonc0), "check", "--format=json", str(src)], cwd=repo_root)
    p1 = run_cmd([str(wonc), "check", "--format=json", str(src)], cwd=repo_root)

    r0 = parse_wonc0_check(p0)
    r1 = parse_wonc_check(p1)

    # 退出码规范化：0 vs 非0（且对具体码进行记录）
    exit_match = (r0.exit_code == 0) == (r1.exit_code == 0)

    # 诊断码对比：比较首条诊断码或空集
    first_c0 = r0.codes[0] if r0.codes else ""
    first_c1 = r1.codes[0] if r1.codes else ""
    code_match = (first_c0 == first_c1)

    # 诊断位置对比：首条诊断的 line:col（无诊断时均为空即匹配）
    first_l0 = r0.locations[0] if r0.locations else ""
    first_l1 = r1.locations[0] if r1.locations else ""
    loc_match = (first_l0 == first_l1)

    b0: Optional[BuildResult] = None
    b1: Optional[BuildResult] = None
    c11_status = "N/A"

    if check_c11 and r0.exit_code == 0:
        with tempfile.TemporaryDirectory(prefix="won_diff_b_") as td:
            td_path = Path(td)
            b0 = run_wonc0_build(wonc0, src, td_path, repo_root)
            b1 = run_wonc_build(wonc, src, td_path, repo_root)
            if (b0.exit_code == 0) != (b1.exit_code == 0):
                c11_status = "BUILD_MISMATCH"
            elif b0.c_emitted and b1.c_emitted:
                c11_status = "IDENTICAL" if b0.c_sha256 == b1.c_sha256 else "DIFF"
            elif not b0.c_emitted and not b1.c_emitted:
                c11_status = "N/A"
            else:
                c11_status = "DIFF"

    reasons: List[str] = []
    if not exit_match:
        reasons.append(f"exit({r0.exit_code}!={r1.exit_code})")
    if not code_match:
        reasons.append(f"code({first_c0 or 'none'}!={first_c1 or 'none'})")
    if not loc_match:
        reasons.append(f"loc({first_l0 or 'none'}!={first_l1 or 'none'})")
    if c11_status in ("DIFF", "BUILD_MISMATCH"):
        reasons.append(f"c11({c11_status})")

    overall = "MATCH" if not reasons else "MISMATCH"
    return FileDiff(
        path=rel_path,
        category=category,
        wonc0_check=r0,
        wonc_check=r1,
        wonc0_build=b0,
        wonc_build=b1,
        exit_match=exit_match,
        code_match=code_match,
        loc_match=loc_match,
        c11_status=c11_status,
        overall=overall,
        mismatch_reasons=reasons,
    )


def format_check_cell(res: CheckResult) -> str:
    code = res.codes[0] if res.codes else "-"
    loc = res.locations[0] if res.locations else "-"
    return f"rc={res.exit_code} {code}@{loc}"


def render_markdown_table(diffs: List[FileDiff], known_gaps: Dict[str, List[str]]) -> str:
    """生成 Markdown 格式的差分报告表格。"""
    lines: List[str] = []
    total = len(diffs)
    matches = sum(1 for d in diffs if d.overall == "MATCH")
    mismatches = total - matches

    lines.append("# WON Differential Test Report (`wonc0` vs `wonc`)")
    lines.append("")
    lines.append(f"- Total files tested: **{total}**")
    lines.append(f"- Exact matches: **{matches}**")
    lines.append(f"- Mismatches (parity gaps): **{mismatches}**")
    lines.append("")
    lines.append("| File | Category | `wonc0` (`rc code@loc`) | `wonc` (`rc code@loc`) | C11 | Gate |")
    lines.append("| :--- | :--- | :--- | :--- | :--- | :--- |")

    for d in diffs:
        if d.overall == "MATCH":
            gate = "MATCH"
        elif d.path in known_gaps and sorted(d.mismatch_reasons) == sorted(known_gaps[d.path]):
            gate = "KNOWN_GAP"
        elif d.path in known_gaps and set(d.mismatch_reasons).issubset(set(known_gaps[d.path])):
            gate = "IMPROVED"
        else:
            gate = "REGRESSION"
        lines.append(
            f"| `{d.path}` | {d.category} | `{format_check_cell(d.wonc0_check)}` | "
            f"`{format_check_cell(d.wonc_check)}` | {d.c11_status} | {gate} |"
        )
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description="WON differential test harness (wonc0 vs wonc)")
    parser.add_argument("--wonc0", default="compiler/poc/bin/wonc", help="Path to reference Go compiler (wonc0)")
    parser.add_argument("--wonc", default="", help="Path to self-hosted WON compiler (wonc2)")
    parser.add_argument("--bootstrap", action="store_true", help="Build wonc1->wonc2 from wonc0 automatically")
    parser.add_argument("--skip-c11", action="store_true", help="Skip C11 build comparison")
    parser.add_argument("--baseline", default="", help="Path to baseline JSON of known parity gaps")
    parser.add_argument("--update-baseline", default="", help="Write current mismatches to baseline JSON")
    parser.add_argument("--strict", action="store_true", help="Exit non-zero on ANY mismatch (ignore baseline)")
    parser.add_argument("--report", default="", help="Write Markdown report table to file")
    args = parser.parse_args()

    repo_root = Path(__file__).resolve().parent.parent
    wonc0 = (repo_root / args.wonc0).resolve() if not Path(args.wonc0).is_absolute() else Path(args.wonc0)
    if not wonc0.exists():
        print(f"ERROR: wonc0 not found at {wonc0}", file=sys.stderr)
        return 2

    tmp_boot_dir: Optional[tempfile.TemporaryDirectory[str]] = None
    try:
        if args.bootstrap or not args.wonc:
            tmp_boot_dir = tempfile.TemporaryDirectory(prefix="won_boot_")
            wonc = bootstrap_wonc(wonc0, repo_root, Path(tmp_boot_dir.name))
        else:
            wonc = (repo_root / args.wonc).resolve() if not Path(args.wonc).is_absolute() else Path(args.wonc)
            if not wonc.exists():
                print(f"ERROR: wonc not found at {wonc}", file=sys.stderr)
                return 2

        targets = collect_target_files(repo_root)
        diffs: List[FileDiff] = []
        for cat, src in targets:
            diffs.append(compare_file(repo_root, wonc0, wonc, cat, src, check_c11=not args.skip_c11))

        known_gaps: Dict[str, List[str]] = {}
        if args.baseline:
            base_path = Path(args.baseline)
            if not base_path.is_absolute():
                base_path = repo_root / base_path
            if base_path.exists():
                raw = json.loads(base_path.read_text(encoding="utf-8"))
                known_gaps = raw.get("known_gaps", {})

        if args.update_baseline:
            out_base = Path(args.update_baseline)
            if not out_base.is_absolute():
                out_base = repo_root / out_base
            out_base.parent.mkdir(parents=True, exist_ok=True)
            payload = {
                "schema": "won.diff-baseline/v1",
                "total_files": len(diffs),
                "matches": sum(1 for d in diffs if d.overall == "MATCH"),
                "mismatches": sum(1 for d in diffs if d.overall == "MISMATCH"),
                "known_gaps": {d.path: d.mismatch_reasons for d in diffs if d.overall == "MISMATCH"},
            }
            out_base.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
            known_gaps = payload["known_gaps"]

        md = render_markdown_table(diffs, known_gaps)
        print(md)
        if args.report:
            rep_path = Path(args.report)
            if not rep_path.is_absolute():
                rep_path = repo_root / rep_path
            rep_path.parent.mkdir(parents=True, exist_ok=True)
            rep_path.write_text(md, encoding="utf-8")

        regressions: List[FileDiff] = []
        improvements: List[FileDiff] = []
        for d in diffs:
            if d.overall == "MATCH":
                if d.path in known_gaps:
                    improvements.append(d)
                continue
            if args.strict or not args.baseline:
                regressions.append(d)
            else:
                if d.path not in known_gaps:
                    regressions.append(d)
                elif not set(d.mismatch_reasons).issubset(set(known_gaps[d.path])):
                    regressions.append(d)

        matches = sum(1 for d in diffs if d.overall == "MATCH")
        mismatches = len(diffs) - matches
        print(
            f"DIFF SUMMARY: total={len(diffs)} match={matches} mismatch={mismatches} "
            f"improved={len(improvements)} regressions={len(regressions)}"
        )
        if regressions:
            print("REGRESSIONS DETECTED:", file=sys.stderr)
            for r in regressions:
                print(f"  - {r.path}: {', '.join(r.mismatch_reasons)}", file=sys.stderr)
            return 1
        return 0
    finally:
        if tmp_boot_dir is not None:
            tmp_boot_dir.cleanup()


if __name__ == "__main__":
    sys.exit(main())
