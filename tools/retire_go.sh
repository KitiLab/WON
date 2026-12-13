#!/usr/bin/env bash
# WON 去 Go 退役脚本 (ADR-010 Criterion 10 — 仅在仓库所有者明确批准且全部门禁通过后手动执行)
# 用法:
#   bash tools/retire_go.sh --dry-run [--seed <path/to/wonc_seed.c>]
#   bash tools/retire_go.sh --confirm-owner-approval [--seed <path/to/wonc_seed.c>]
#
# 本脚本不会在构建或验证流程中自动运行。

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DRY_RUN=0
OWNER_APPROVED=0
SEED_C="${REPO_ROOT}/bootstrap/seed/wonc.won.c"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run)
            DRY_RUN=1
            shift
            ;;
        --confirm-owner-approval)
            OWNER_APPROVED=1
            shift
            ;;
        --seed)
            SEED_C="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: bash tools/retire_go.sh [--dry-run | --confirm-owner-approval] [--seed <seed.c>]"
            exit 0
            ;;
        *)
            echo "ERROR: unknown argument: $1" >&2
            exit 2
            ;;
    esac
done

if [[ "$DRY_RUN" -eq 0 && "$OWNER_APPROVED" -eq 0 ]]; then
    echo "ERROR: ADR-010 Criterion 10 requires explicit owner approval." >&2
    echo "Run with --dry-run first, or pass --confirm-owner-approval to execute." >&2
    exit 1
fi

CC_BIN="${CC:-}"
if [[ -z "$CC_BIN" ]]; then
    if command -v clang >/dev/null 2>&1; then
        CC_BIN="clang"
    elif command -v gcc >/dev/null 2>&1; then
        CC_BIN="gcc"
    else
        echo "ERROR: neither clang nor gcc found in PATH." >&2
        exit 1
    fi
fi

echo "==> [retire_go] Repo root: ${REPO_ROOT}"
echo "==> [retire_go] Mode: $([[ "$DRY_RUN" -eq 1 ]] && echo 'DRY-RUN (no destructive changes)' || echo 'EXECUTE (owner approved)')"
echo "==> [retire_go] C11 seed: ${SEED_C}"

# 步骤 1：核查已提交的纯文本 C11 种子（严禁仓库内提交二进制文件）
if [[ ! -f "$SEED_C" ]]; then
    echo "ERROR: committed C11 seed not found at ${SEED_C}" >&2
    echo "Generate and commit a verified Stage-2 C11 seed (e.g. bootstrap/seed/wonc.won.c) before retiring Go." >&2
    exit 1
fi

if file "$SEED_C" | grep -qiE "ELF|Mach-O|PE32|executable|binary"; then
    echo "ERROR: ${SEED_C} appears to be a binary file; ADR-010 forbids checked-in binaries." >&2
    exit 1
fi

# 步骤 2：在无 Go 环境下从 C11 种子冷启动构建 wonc_seed -> wonc_stage2 -> wonc_stage3 并验证收敛
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/won_retire_go.XXXXXX")"
trap 'rm -rf "${TMP_DIR}"' EXIT

echo "==> [retire_go] Step 1: Compiling Go-free C11 seed with ${CC_BIN}..."
"${CC_BIN}" -std=c11 -O2 -I"${REPO_ROOT}/std/runtime" "${SEED_C}" -o "${TMP_DIR}/wonc_seed"

echo "==> [retire_go] Step 2: Rebuilding Stage-2 and Stage-3 strictly from WON sources (strict mode, no bypass)..."
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc_seed" build -o "${TMP_DIR}/wonc_s2" compiler/wonc/main.won)
(cd "${REPO_ROOT}" && "${TMP_DIR}/wonc_s2" build -o "${TMP_DIR}/wonc_s3" compiler/wonc/main.won)

if ! cmp -s "${TMP_DIR}/wonc_s2.won.c" "${TMP_DIR}/wonc_s3.won.c"; then
    echo "ERROR: Stage-2 and Stage-3 C11 outputs diverged; aborting Go retirement." >&2
    exit 1
fi
echo "==> [retire_go] Stage-2 == Stage-3 bit-for-bit convergence verified."

# 步骤 3：若仍存在 wonc0，核查严格零差距门禁
if [[ -x "${REPO_ROOT}/compiler/poc/bin/wonc" ]]; then
    echo "==> [retire_go] Step 3: Running strict differential parity gate (0 mismatches required)..."
    (cd "${REPO_ROOT}" && python3 tools/diff_harness.py --wonc0 compiler/poc/bin/wonc --wonc "${TMP_DIR}/wonc_s2" --strict)
fi

if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "==> [DRY-RUN] Would remove: compiler/poc/"
    echo "==> [DRY-RUN] Would remove Go CI workflow: .github/workflows/ci.yml"
    echo "==> [DRY-RUN] Would run Go-free verification suite: tools/run_golden_tests.py, tools/run_selfhosted_tests.py, tools/test_won_cli.py, tools/check_markdown_links.py"
    echo "DRY-RUN COMPLETE: pre-flight checks passed."
    exit 0
fi

# 步骤 4：移除 Go 参考编译器与 Go CI 作业
echo "==> [retire_go] Step 4: Removing compiler/poc/ and .github/workflows/ci.yml..."
rm -rf "${REPO_ROOT}/compiler/poc"
rm -f "${REPO_ROOT}/.github/workflows/ci.yml"

# 步骤 5：在完全无 Go 状态下重跑全量测试套件
echo "==> [retire_go] Step 5: Re-running full Go-free test suite..."
(cd "${REPO_ROOT}" && python3 tools/run_golden_tests.py --wonc "${TMP_DIR}/wonc_s2" --asan)
(cd "${REPO_ROOT}" && python3 tools/run_selfhosted_tests.py --wonc "${TMP_DIR}/wonc_s2" --asan)
(cd "${REPO_ROOT}" && WONC_BIN="${TMP_DIR}/wonc_s2" python3 tools/test_won_cli.py)
(cd "${REPO_ROOT}" && python3 tools/check_markdown_links.py)

echo "GO RETIREMENT COMPLETE: repository builds and passes all suites without Go."
