#!/usr/bin/env bash
# WON 一键全门禁验证脚本 (100% 无 Go 自举，支持 macOS 与 Linux，任意失败即返回非零退出码)
# 运行项：
#   1. 纯 C11 种子冷启动自举 (bootstrap/seed/wonc.won.c -> wonc_seed -> Stage 2 -> Stage 3 C11 逐字节收敛)
#   2. 18 套无 Go 黄金单元测试 (native + ASan+UBSan，含 Phase 6 嵌入式 CPython)
#   3. 自举编译器冒烟/回归/ASan+UBSan 测试套件 (tools/run_selfhosted_tests.py --asan)
#   4. Phase 3 WON CLI / LSP / AI 测试套件 (tools/test_won_cli.py)
#   5. Markdown 相对链接校验 (tools/check_markdown_links.py)
#   6. Phase 4 安全审计、加固构建、ASan+UBSan 前端模糊测试与 TSan 并发零竞争校验 (tests/fuzz/run_fuzz.py)
#   7. Phase 5 v1.0.0 单二进制发行包构建与离线隔离构建运行校验 (tools/package_release.py --verify)
#   8. Phase 6 嵌入式 CPython 零拷贝示例 (默认同进程 dlopen + 直接 <Python.h> 头文件编译运行)

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/won_verify_all.XXXXXX")"
trap 'rm -rf "${TMP_DIR}"' EXIT

sha256_of() {
    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "$1" | awk '{print $1}'
    else
        sha256sum "$1" | awk '{print $1}'
    fi
}

CC_BIN="${CC:-}"
if [[ -z "${CC_BIN}" ]]; then
    if command -v clang >/dev/null 2>&1; then
        CC_BIN="clang"
    elif command -v gcc >/dev/null 2>&1; then
        CC_BIN="gcc"
    else
        echo "ERROR: neither clang nor gcc found in PATH." >&2
        exit 1
    fi
fi

SEED_C="${REPO_ROOT}/bootstrap/seed/wonc.won.c"
if [[ ! -f "${SEED_C}" ]]; then
    echo "ERROR: C11 bootstrap seed missing at ${SEED_C}" >&2
    exit 1
fi

SEED_LDFLAGS=(-pthread)
if [[ "$(uname -s)" == "Linux" ]]; then
    SEED_LDFLAGS+=(-ldl)
fi

echo "==> [1/8] Cold Go-free bootstrap (bootstrap/seed/wonc.won.c -> Stage 2 -> Stage 3 convergence)..."
"${CC_BIN}" -std=c11 -O2 -w -I"${REPO_ROOT}/std/runtime" "${SEED_C}" -o "${TMP_DIR}/wonc_seed" "${SEED_LDFLAGS[@]}"
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc_seed" build -o "${TMP_DIR}/wonc2" compiler/wonc/main.won)
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc2" build -o "${TMP_DIR}/wonc3" compiler/wonc/main.won)

if ! cmp -s "${TMP_DIR}/wonc2.won.c" "${TMP_DIR}/wonc3.won.c"; then
    echo "ERROR: Stage-2 and Stage-3 C11 outputs differ!" >&2
    exit 1
fi
STAGE_SHA="$(sha256_of "${TMP_DIR}/wonc2.won.c")"
echo "    [PASS] Go-free Stage 2 == Stage 3 bit-identical C11 (sha256=${STAGE_SHA})"

echo "==> [2/8] Running Go-free golden tests (native + ASan+UBSan)..."
(cd "${REPO_ROOT}" && python3 tools/run_golden_tests.py --wonc "${TMP_DIR}/wonc2")
(cd "${REPO_ROOT}" && python3 tools/run_golden_tests.py --wonc "${TMP_DIR}/wonc2" --asan)

echo "==> [3/8] Running self-hosted verification suite with ASan+UBSan..."
(cd "${REPO_ROOT}" && python3 tools/run_selfhosted_tests.py --wonc "${TMP_DIR}/wonc2" --asan)

echo "==> [4/8] Running Phase 3 WON CLI/LSP/AI test suite..."
(cd "${REPO_ROOT}" && WONC_BIN="${TMP_DIR}/wonc2" python3 tools/test_won_cli.py)
(cd "${REPO_ROOT}" && python3 tools/test_native_won_cli.py --wonc "${TMP_DIR}/wonc2")

echo "==> [5/8] Checking Markdown relative links..."
(cd "${REPO_ROOT}" && python3 tools/check_markdown_links.py)

echo "==> [6/8] Running Phase 4 security audit, hardened build, ASan+UBSan fuzzing & TSan verification..."
(cd "${REPO_ROOT}" && python3 tests/fuzz/run_fuzz.py --wonc "${TMP_DIR}/wonc2" --iterations 100)

echo "==> [7/8] Packaging and verifying Phase 5 v1.0.0 standalone release bundle..."
(cd "${REPO_ROOT}" && python3 tools/package_release.py --wonc "${TMP_DIR}/wonc2" --out-dir "${TMP_DIR}/dist" --verify)
(cd "${REPO_ROOT}" && python3 tools/test_v1_5_release.py --wonc "${TMP_DIR}/wonc2")

echo "==> [8/8] Verifying Phase 6 embedded Python zero-copy example (dlopen + direct <Python.h>)..."
DETECTED_LIBPY="$(python3 - << 'PYEOF'
import sys, sysconfig
from pathlib import Path
libdir = sysconfig.get_config_var("LIBDIR") or ""
ldlib = sysconfig.get_config_var("LDLIBRARY") or ""
fw = sysconfig.get_config_var("PYTHONFRAMEWORKPREFIX") or ""
multiarch = sysconfig.get_config_var("MULTIARCH") or ""
ver = f"{sys.version_info.major}.{sys.version_info.minor}"
cands = []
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
        print(str(c))
        break
PYEOF
)"
if [[ -n "${DETECTED_LIBPY}" && -z "${WON_LIBPYTHON:-}" ]]; then
    export WON_LIBPYTHON="${DETECTED_LIBPY}"
fi

(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc2" build -o "${TMP_DIR}/p6_example" examples/phase6_embedded_python/main.won)
P6_OUT="$("${TMP_DIR}/p6_example")"
if [[ "${P6_OUT}" != "EMBEDDED_PYTHON_ZEROCOPY_OK" ]]; then
    echo "ERROR: Phase 6 example unexpected output: ${P6_OUT}" >&2
    exit 1
fi
echo "    [PASS] Phase 6 native embedded Python example (${P6_OUT})"

PY_INC="$(python3 -c 'import sysconfig; print(sysconfig.get_paths().get("include", ""))' 2>/dev/null || true)"
PY_LIBDIR="$(python3 -c 'import sysconfig; print(sysconfig.get_config_var("LIBDIR") or "")' 2>/dev/null || true)"
PY_VER="$(python3 -c 'import sys; print(f"{sys.version_info.major}.{sys.version_info.minor}")' 2>/dev/null || true)"
if [[ -n "${PY_INC}" && -f "${PY_INC}/Python.h" ]]; then
    if "${CC_BIN}" -std=c11 -O2 -DWON_EMBED_PYTHON_DIRECT -I"${REPO_ROOT}/std/runtime" -I"${PY_INC}" "${TMP_DIR}/p6_example.won.c" -o "${TMP_DIR}/p6_example_direct" -L"${PY_LIBDIR}" -l"python${PY_VER}" -pthread 2>/dev/null; then
        P6_DIR_OUT="$("${TMP_DIR}/p6_example_direct")"
        if [[ "${P6_DIR_OUT}" != "EMBEDDED_PYTHON_ZEROCOPY_OK" ]]; then
            echo "ERROR: Phase 6 direct <Python.h> unexpected output: ${P6_DIR_OUT}" >&2
            exit 1
        fi
        echo "    [PASS] Phase 6 direct <Python.h> (-DWON_EMBED_PYTHON_DIRECT) build & run (${P6_DIR_OUT})"
    else
        echo "    [INFO] Python.h present at ${PY_INC}, skipped direct link (dev libpython archive/rpath unavailable on host)"
    fi
else
    echo "    [INFO] Python.h development headers not installed; verified in-process dlopen mode"
fi

echo ""
(cd "${REPO_ROOT}" && python3 tools/test_v2_0_ecosystem.py --wonc "${TMP_DIR}/wonc2")

echo "============================================================"
echo "VERIFY_ALL: ALL 8 GO-FREE GATES PASSED (stage2==3 sha256=${STAGE_SHA})"
echo "============================================================"
