#!/bin/sh
# WON v1.5 一键安装脚本 (< 30s 从零到原生二进制: wonc + won)
# 用法:
#   sh install.sh [--prefix "$HOME/.won"] [--from-source .] [--verify]
set -eu

PREFIX="${HOME}/.won"
SRC_DIR=""
DO_VERIFY=0

while [ $# -gt 0 ]; do
    case "$1" in
        --prefix)
            PREFIX="$2"
            shift 2
            ;;
        --from-source)
            SRC_DIR="$2"
            shift 2
            ;;
        --verify)
            DO_VERIFY=1
            shift 1
            ;;
        -h|--help)
            echo "Usage: sh install.sh [--prefix DIR] [--from-source REPO_DIR] [--verify]"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

if [ -z "${SRC_DIR}" ]; then
    SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
    if [ -f "${SCRIPT_DIR}/bootstrap/seed/wonc.won.c" ]; then
        SRC_DIR="${SCRIPT_DIR}"
    else
        echo "install.sh error: run inside a WON checkout or pass --from-source <path>" >&2
        exit 1
    fi
fi

CC_BIN="${CC:-}"
if [ -z "${CC_BIN}" ]; then
    if command -v clang >/dev/null 2>&1; then
        CC_BIN="clang"
    elif command -v gcc >/dev/null 2>&1; then
        CC_BIN="gcc"
    elif command -v cc >/dev/null 2>&1; then
        CC_BIN="cc"
    else
        echo "install.sh error: no C11 compiler (cc/clang/gcc) found in PATH" >&2
        exit 1
    fi
fi

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/won_install_XXXXXX")"
trap 'rm -rf "${TMP_DIR}"' EXIT

LDFLAGS="-lm -lpthread"
if [ "$(uname -s)" = "Linux" ]; then
    LDFLAGS="${LDFLAGS} -ldl"
fi

echo "==> [1/3] Bootstrapping Stage-1 wonc from C11 seed (${CC_BIN})..."
"${CC_BIN}" -std=c11 -O2 -w -I"${SRC_DIR}/std/runtime" "${SRC_DIR}/bootstrap/seed/wonc.won.c" -o "${TMP_DIR}/wonc_seed" ${LDFLAGS}

mkdir -p "${PREFIX}/bin" "${PREFIX}/std"
echo "==> [2/3] Building Stage-2 native wonc & zero-Python won CLI into ${PREFIX}/bin..."
(cd "${SRC_DIR}" && "${TMP_DIR}/wonc_seed" build -o "${PREFIX}/bin/wonc" compiler/wonc/main.won)
(cd "${SRC_DIR}" && "${PREFIX}/bin/wonc" build --release -o "${PREFIX}/bin/won" compiler/won/main.won)
cp -R "${SRC_DIR}/std/." "${PREFIX}/std/"

echo "==> [3/3] Installed WON toolchain to ${PREFIX}/bin"
echo "    wonc: ${PREFIX}/bin/wonc"
echo "    won : ${PREFIX}/bin/won"

if [ "${DO_VERIFY}" -eq 1 ]; then
    WONC_BIN="${PREFIX}/bin/wonc" "${PREFIX}/bin/won" version --format=json
    WONC_BIN="${PREFIX}/bin/wonc" "${PREFIX}/bin/won" doctor --format=json
fi

echo "Add to your shell profile:"
echo "    export PATH=\"${PREFIX}/bin:\$PATH\""
