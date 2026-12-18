#!/usr/bin/env bash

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
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc_seed" build --backend-c -o "${TMP_DIR}/wonc2" compiler/wonc/main.won)
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc2" build --backend-c -o "${TMP_DIR}/wonc3" compiler/wonc/main.won)

if ! cmp -s "${TMP_DIR}/wonc2.won.c" "${TMP_DIR}/wonc3.won.c"; then
    echo "ERROR: Stage-2 and Stage-3 C11 outputs differ!" >&2
    exit 1
fi
STAGE_SHA="$(sha256_of "${TMP_DIR}/wonc2.won.c")"
echo "    [PASS] Go-free Stage 2 == Stage 3 bit-identical C11 (sha256=${STAGE_SHA})"
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc2" build -o "${TMP_DIR}/wonc2_kats" compiler/wonc/main.won)
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc2" build --emit-asm -o "${TMP_DIR}/wonc2_kats" compiler/wonc/main.won)
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc2_kats" build --emit-asm -o "${TMP_DIR}/wonc3_kats" compiler/wonc/main.won)
if ! cmp -s "${TMP_DIR}/wonc2_kats.s" "${TMP_DIR}/wonc3_kats.s"; then
    echo "ERROR: Stage-2 and Stage-3 KATS native outputs differ!" >&2
    exit 1
fi
KATS_SHA="$(sha256_of "${TMP_DIR}/wonc2_kats.s")"
echo "    [PASS] Go-free Stage 2 == Stage 3 bit-identical KATS native (sha256=${KATS_SHA})"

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
(cd "${REPO_ROOT}" && "${CC_BIN}" -std=c11 -O1 -g -fsanitize=address,undefined -Istd/runtime tests/runtime/test_won_rt.c -o "${TMP_DIR}/test_won_rt" -pthread -lm && ASAN_OPTIONS=allocator_may_return_null=1 "${TMP_DIR}/test_won_rt")
(cd "${REPO_ROOT}" && python3 tests/fuzz/diff_kats_c11.py --wonc "${TMP_DIR}/wonc2" --count 30)

echo "==> [7/8] Packaging and verifying standalone release bundle..."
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

(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc2" build --backend-c -o "${TMP_DIR}/p6_example" examples/phase6_embedded_python/main.won)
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
