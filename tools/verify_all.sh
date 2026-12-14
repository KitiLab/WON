#!/usr/bin/env bash
# WON 一键全门禁验证脚本 (支持 macOS 与 Linux，任意失败即返回非零退出码)
# 运行项：
#   1. Go 参考编译器 (wonc0) 构建、go vet 与 go test (Linux/含 GNU gcc 跑全量；macOS 仅 Apple Clang 时与 ci.yml macOS 作业对齐)
#   2. 自举编译器 Stage 1 -> Stage 2 -> Stage 3 构建与 C11 逐字节收敛 (cmp)
#   3. 差分测试门禁 (tools/diff_harness.py --baseline tests/golden/diff_baseline.json)
#   4. 无 Go 黄金单元测试 (native + ASan+UBSan)
#   5. 自举编译器冒烟/回归/ASan+UBSan 测试套件 (tools/run_selfhosted_tests.py --asan)
#   6. Phase 3 WON CLI / LSP / AI 测试套件 (tools/test_won_cli.py)
#   7. Markdown 相对链接校验 (tools/check_markdown_links.py)
#   8. Phase 4 安全审计、加固构建、ASan+UBSan 前端模糊测试与 TSan 并发零竞争校验 (tests/fuzz/run_fuzz.py)
#   9. Phase 5 v1.0.0 单二进制发行包构建与离线隔离构建运行校验 (tools/package_release.py --verify)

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

has_real_gnu_gcc() {
    command -v gcc >/dev/null 2>&1 && gcc --version 2>&1 | grep -qiE "free software foundation|gcc" && ! gcc --version 2>&1 | grep -qi "clang"
}

echo "==> [1/9] Building and testing Go reference oracle (wonc0)..."
if ! command -v go >/dev/null 2>&1; then
    echo "ERROR: 'go' not found in PATH. Install Go >= 1.22 to run full verification." >&2
    exit 1
fi

WONC0_BIN="${TMP_DIR}/wonc0"
(cd "${REPO_ROOT}/compiler/poc" && go build -o "${WONC0_BIN}" ./cmd/wonc)
(cd "${REPO_ROOT}/compiler/poc" && go vet ./...)

if [[ "$(uname -s)" == "Darwin" ]] && ! has_real_gnu_gcc; then
    echo "    [INFO] macOS detected without GNU gcc (only Apple Clang shim); running macOS-compatible Go suite matching .github/workflows/ci.yml"
    (cd "${REPO_ROOT}/compiler/poc" && go test -count=1 ./cmd/... ./internal/bindgen/... ./internal/borrow/... ./internal/cache/... ./internal/cfg/... ./internal/checker/... ./internal/codegen ./internal/drop/... ./internal/lexer/... ./internal/module/... ./internal/parser/... ./internal/symbols/... ./internal/tir/... ./internal/toolchain/... ./internal/types/... ./tests/...)
    (cd "${REPO_ROOT}/compiler/poc" && go test -count=1 ./internal/codegen/c11 -run "TestSupportedTargetsValidateAndParse|TestHostTargetMatchesRuntime|TestEmitterHeaderReflectsTarget|TestC11RealZlibRoundTripFromTIR|TestC11GenericMonomorphizationNativeExecution|TestGenericsFailClosedOnDeferredTraitBoundsAndUnresolvableTypeArgs")
else
    (cd "${REPO_ROOT}/compiler/poc" && go test -count=1 ./...)
fi

# 恢复 go test 可能改写的绑定缓存文件，避免污染工作区
if command -v git >/dev/null 2>&1 && [[ -d "${REPO_ROOT}/.git" ]]; then
    (cd "${REPO_ROOT}" && git checkout -- bindings/zlib/generated/zlib_binding.json 2>/dev/null || true)
fi

echo "==> [2/9] Running Stage 1 -> Stage 2 -> Stage 3 self-hosting bootstrap & convergence..."
(cd "${REPO_ROOT}" && "${WONC0_BIN}" build -no-cache -o "${TMP_DIR}/wonc1" compiler/wonc/main.won)
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc1" build -o "${TMP_DIR}/wonc2" compiler/wonc/main.won)
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc2" build -o "${TMP_DIR}/wonc3" compiler/wonc/main.won)

if ! cmp -s "${TMP_DIR}/wonc2.won.c" "${TMP_DIR}/wonc3.won.c"; then
    echo "ERROR: Stage-2 and Stage-3 C11 outputs differ!" >&2
    exit 1
fi
STAGE_SHA="$(sha256_of "${TMP_DIR}/wonc2.won.c")"
echo "    [PASS] Stage 2 == Stage 3 bit-identical C11 (sha256=${STAGE_SHA})"

echo "==> [3/9] Running differential test harness against baseline..."
(cd "${REPO_ROOT}" && python3 tools/diff_harness.py --wonc0 "${WONC0_BIN}" --wonc "${TMP_DIR}/wonc2" --baseline tests/golden/diff_baseline.json | tail -n 5)

echo "==> [4/9] Running Go-free golden tests (native + ASan+UBSan)..."
(cd "${REPO_ROOT}" && python3 tools/run_golden_tests.py --wonc "${TMP_DIR}/wonc2")
(cd "${REPO_ROOT}" && python3 tools/run_golden_tests.py --wonc "${TMP_DIR}/wonc2" --asan)

echo "==> [5/9] Running self-hosted verification suite with ASan+UBSan..."
(cd "${REPO_ROOT}" && python3 tools/run_selfhosted_tests.py --wonc "${TMP_DIR}/wonc2" --wonc0 "${WONC0_BIN}" --asan)

echo "==> [6/9] Running Phase 3 WON CLI/LSP/AI test suite..."
(cd "${REPO_ROOT}" && WONC_BIN="${TMP_DIR}/wonc2" python3 tools/test_won_cli.py)

echo "==> [7/9] Checking Markdown relative links..."
(cd "${REPO_ROOT}" && python3 tools/check_markdown_links.py)

echo "==> [8/9] Running Phase 4 security audit, hardened build, ASan+UBSan fuzzing & TSan verification..."
(cd "${REPO_ROOT}" && python3 tests/fuzz/run_fuzz.py --wonc "${TMP_DIR}/wonc2" --iterations 100)

echo "==> [9/9] Packaging and verifying Phase 5 v1.0.0 standalone release bundle..."
(cd "${REPO_ROOT}" && python3 tools/package_release.py --wonc "${TMP_DIR}/wonc2" --out-dir "${TMP_DIR}/dist" --verify)

echo ""
echo "============================================================"
echo "VERIFY_ALL: ALL 9 GATES PASSED (stage2==3 sha256=${STAGE_SHA})"
echo "============================================================"
