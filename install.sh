#!/bin/sh
#   curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/KitiLab/WON/main/install.sh | sh -s -- --version v4.0.1 --verify
#   sh install.sh [--prefix "$HOME/.won"] [--version latest|v4.0.1] [--from-source .] [--verify] [--skip-checksum] [--no-modify-path]
set -eu

REPO="${WON_REPO:-KitiLab/WON}"
PREFIX="${WON_HOME:-${HOME}/.won}"
VERSION="${WON_VERSION:-}"
SRC_DIR=""
DO_VERIFY=0
FORCE_SOURCE=0
SKIP_CHECKSUM=0
CUSTOM_PREFIX=0
NO_MODIFY_PATH="${WON_NO_MODIFY_PATH:-0}"
NO_INTEGRATIONS="${WON_NO_INTEGRATIONS:-0}"

while [ $# -gt 0 ]; do
    case "$1" in
        --prefix)
            PREFIX="$2"
            CUSTOM_PREFIX=1
            shift 2
            ;;
        --version)
            VERSION="$2"
            shift 2
            ;;
        --from-source)
            SRC_DIR="$2"
            FORCE_SOURCE=1
            shift 2
            ;;
        --verify)
            DO_VERIFY=1
            shift 1
            ;;
        --skip-checksum)
            SKIP_CHECKSUM=1
            shift 1
            ;;
        --no-modify-path)
            NO_MODIFY_PATH=1
            shift 1
            ;;
        --no-integrations)
            NO_INTEGRATIONS=1
            shift 1
            ;;
        -h|--help)
            echo "Usage: sh install.sh [--prefix DIR] [--version latest|vX.Y.Z] [--from-source REPO_DIR] [--verify] [--no-modify-path] [--no-integrations]"
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

detect_target() {
    os="$(uname -s)"
    arch="$(uname -m)"
    case "${os}" in
        Darwin)
            case "${arch}" in
                arm64|aarch64) echo "macos-arm64" ;;
                x86_64|amd64)  echo "macos-x86_64" ;;
                *)             echo "unsupported" ;;
            esac
            ;;
        Linux)
            case "${arch}" in
                x86_64|amd64)  echo "linux-x86_64-gnu" ;;
                arm64|aarch64) echo "linux-arm64-gnu" ;;
                *)             echo "unsupported" ;;
            esac
            ;;
        *)
            echo "unsupported"
            ;;
    esac
}

validate_inputs() {
    case "${REPO}" in
        ""|*/*/*|*[!A-Za-z0-9._/-]*)
            echo "install.sh error: invalid WON_REPO '${REPO}'" >&2
            exit 1
            ;;
        */*) ;;
        *)
            echo "install.sh error: invalid WON_REPO '${REPO}' (expected owner/repo)" >&2
            exit 1
            ;;
    esac
    if [ -z "${PREFIX}" ] || printf '%s' "${PREFIX}" | LC_ALL=C grep -q '["'\''$`;|&\\]' || [ "$(printf '%s\n' "${PREFIX}" | wc -l)" -ne 1 ]; then
        echo "install.sh error: unsafe characters in install prefix" >&2
        exit 1
    fi
    if [ -n "${WON_RELEASE_BASE_URL:-}" ]; then
        case "${WON_RELEASE_BASE_URL}" in
            https://*) ;;
            *)
                echo "install.sh error: WON_RELEASE_BASE_URL must use https://" >&2
                exit 1
                ;;
        esac
    fi
}

shell_single_quote() {
    printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\''/g")"
}

download_file() {
    url="$1"
    dest="$2"
    case "${url}" in
        https://*) ;;
        *)
            echo "install.sh error: refusing non-HTTPS download URL: ${url}" >&2
            return 1
            ;;
    esac
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL --proto '=https' --tlsv1.2 "${url}" -o "${dest}"
    elif command -v wget >/dev/null 2>&1; then
        wget -q --https-only --secure-protocol=TLSv1_2 -O "${dest}" "${url}"
    else
        return 1
    fi
}

verify_tar_safe() {
    tar_path="$1"
    if tar -tzf "${tar_path}" | awk '
        /^\// { exit 1 }
        /(^|\/)\.\.(\/|$)/ { exit 1 }
    '; then
        :
    else
        echo "install.sh error: unsafe path entry detected in archive ${tar_path}" >&2
        exit 1
    fi
    if tar -tvzf "${tar_path}" | awk '/^[lhcbp]/ { exit 1 }'; then
        :
    else
        echo "install.sh error: symlink, hardlink, device, or FIFO entry refused in archive ${tar_path}" >&2
        exit 1
    fi
}

sha256_file() {
    f="$1"
    if command -v sha256sum >/dev/null 2>&1; then
        sha256sum "${f}" | awk '{print $1}'
    elif command -v shasum >/dev/null 2>&1; then
        shasum -a 256 "${f}" | awk '{print $1}'
    else
        echo ""
    fi
}

install_from_source() {
    repo_dir="$1"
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

    LDFLAGS="-lm -lpthread"
    if [ "$(uname -s)" = "Linux" ]; then
        LDFLAGS="${LDFLAGS} -ldl"
    fi

    echo "==> [1/3] Bootstrapping Stage-1 wonc from C11 seed (${CC_BIN})..."
    "${CC_BIN}" -std=c11 -O2 -w -I"${repo_dir}/std/runtime" "${repo_dir}/bootstrap/seed/wonc.won.c" -o "${TMP_DIR}/wonc_seed" ${LDFLAGS}

    mkdir -p "${PREFIX}/bin" "${PREFIX}/std"
    echo "==> [2/3] Building Stage-2 native wonc & zero-Python won CLI into ${PREFIX}/bin..."
    (cd "${repo_dir}" && WON_HOME="${repo_dir}" "${TMP_DIR}/wonc_seed" build -o "${PREFIX}/bin/wonc" compiler/wonc/main.won)
    (cd "${repo_dir}" && WON_HOME="${repo_dir}" "${PREFIX}/bin/wonc" build --release -o "${PREFIX}/bin/won" compiler/won/main.won)
    cp -R "${repo_dir}/std/." "${PREFIX}/std/"
    mkdir -p "${PREFIX}/share/won"
    if [ -d "${repo_dir}/editors" ]; then
        rm -rf "${PREFIX}/share/won/editors"
        cp -R "${repo_dir}/editors" "${PREFIX}/share/won/editors"
    fi
    if [ -d "${repo_dir}/os-integration" ]; then
        rm -rf "${PREFIX}/share/won/os-integration"
        cp -R "${repo_dir}/os-integration" "${PREFIX}/share/won/os-integration"
    fi
    if [ -f "${repo_dir}/docs/assets/won-file-icon.svg" ]; then
        cp "${repo_dir}/docs/assets/won-file-icon.svg" "${PREFIX}/share/won/won-file-icon.svg"
    fi
}

try_install_prebuilt() {
    target="$(detect_target)"
    if [ "${target}" = "unsupported" ]; then
        return 1
    fi

    if [ -n "${WON_RELEASE_BASE_URL:-}" ]; then
        base_url="${WON_RELEASE_BASE_URL%/}"
    elif [ -z "${VERSION}" ] || [ "${VERSION}" = "latest" ]; then
        base_url="https://github.com/${REPO}/releases/latest/download"
    else
        tag="${VERSION}"
        case "${tag}" in
            v*) ;;
            *)  tag="v${tag}" ;;
        esac
        base_url="https://github.com/${REPO}/releases/download/${tag}"
    fi

    sums_file="${TMP_DIR}/SHA256SUMS.txt"
    echo "==> [1/3] Checking prebuilt WON release for ${target}..."
    if ! download_file "${base_url}/SHA256SUMS.txt" "${sums_file}" 2>/dev/null; then
        return 1
    fi

    archive_name="$(awk -v tgt="-${target}.tar.gz" '$2 ~ tgt "$" { print $2; exit }' "${sums_file}")"
    expected_sha="$(awk -v tgt="-${target}.tar.gz" '$2 ~ tgt "$" { print $1; exit }' "${sums_file}")"
    if [ -z "${archive_name}" ] || [ -z "${expected_sha}" ]; then
        return 1
    fi
    case "${archive_name}" in
        */*|*..*|won-*-"${target}".tar.gz)
            case "${archive_name}" in
                */*|*..*)
                    echo "install.sh error: unsafe archive name in SHA256SUMS.txt: ${archive_name}" >&2
                    exit 1
                    ;;
            esac
            ;;
        *)
            echo "install.sh error: unexpected archive name in SHA256SUMS.txt: ${archive_name}" >&2
            exit 1
            ;;
    esac

    archive_path="${TMP_DIR}/${archive_name}"
    echo "==> [2/3] Downloading ${archive_name}..."
    if ! download_file "${base_url}/${archive_name}" "${archive_path}"; then
        return 1
    fi

    actual_sha="$(sha256_file "${archive_path}")"
    if [ -z "${actual_sha}" ]; then
        if [ "${SKIP_CHECKSUM}" -ne 1 ]; then
            echo "install.sh error: neither sha256sum nor shasum found; refusing unverified download (pass --skip-checksum to override)" >&2
            exit 1
        fi
    elif [ "${actual_sha}" != "${expected_sha}" ]; then
        echo "install.sh error: SHA-256 mismatch for ${archive_name}" >&2
        echo "  expected: ${expected_sha}" >&2
        echo "  actual  : ${actual_sha}" >&2
        exit 1
    fi

    verify_tar_safe "${archive_path}"
    tar --no-same-owner --no-same-permissions -xzf "${archive_path}" -C "${TMP_DIR}"
    extracted_dir="${TMP_DIR}/${archive_name%.tar.gz}"
    if [ ! -x "${extracted_dir}/bin/wonc" ] || [ ! -d "${extracted_dir}/std" ]; then
        echo "install.sh error: malformed release archive ${archive_name}" >&2
        exit 1
    fi

    mkdir -p "${PREFIX}/bin" "${PREFIX}/std"
    cp "${extracted_dir}/bin/wonc" "${PREFIX}/bin/wonc.tmp.$$"
    chmod 755 "${PREFIX}/bin/wonc.tmp.$$"
    mv -f "${PREFIX}/bin/wonc.tmp.$$" "${PREFIX}/bin/wonc"
    if [ -f "${extracted_dir}/bin/won" ]; then
        cp "${extracted_dir}/bin/won" "${PREFIX}/bin/won.tmp.$$"
        chmod 755 "${PREFIX}/bin/won.tmp.$$"
        mv -f "${PREFIX}/bin/won.tmp.$$" "${PREFIX}/bin/won"
    fi
    cp -R "${extracted_dir}/std/." "${PREFIX}/std/"
    if [ -d "${extracted_dir}/share/won" ]; then
        mkdir -p "${PREFIX}/share/won"
        cp -R "${extracted_dir}/share/won/." "${PREFIX}/share/won/"
    fi
    return 0
}

dir_in_path() {
    case ":${PATH:-}:" in
        *":$1:"*) return 0 ;;
        *)        return 1 ;;
    esac
}

append_path_to_rc() {
    rc_file="$1"
    if [ -f "${rc_file}" ] && grep -q 'WON toolchain' "${rc_file}" 2>/dev/null; then
        return 0
    fi
    quoted_prefix="$(shell_single_quote "${PREFIX}")"
    {
        printf '
# WON toolchain
'
        printf 'export WON_HOME=%s
' "${quoted_prefix}"
        printf 'export PATH="$WON_HOME/bin:$PATH"
'
    } >> "${rc_file}" 2>/dev/null || return 1
    return 0
}

configure_path_and_symlinks() {
    LINKED_DIR=""
    for cand in /opt/homebrew/bin /usr/local/bin "${HOME}/.local/bin"; do
        if [ -d "${cand}" ] && [ -w "${cand}" ] && dir_in_path "${cand}"; then
            ln -sf "${PREFIX}/bin/wonc" "${cand}/wonc" 2>/dev/null || continue
            if [ -x "${PREFIX}/bin/won" ]; then
                ln -sf "${PREFIX}/bin/won" "${cand}/won" 2>/dev/null || true
            fi
            LINKED_DIR="${cand}"
            break
        fi
    done

    UPDATED_RC=""
    case "${SHELL:-}" in
        */zsh)
            if append_path_to_rc "${HOME}/.zshrc"; then
                UPDATED_RC="${HOME}/.zshrc"
            fi
            [ -f "${HOME}/.zprofile" ] && append_path_to_rc "${HOME}/.zprofile" || true
            ;;
        */bash)
            if append_path_to_rc "${HOME}/.bashrc"; then
                UPDATED_RC="${HOME}/.bashrc"
            fi
            if [ -f "${HOME}/.bash_profile" ]; then
                append_path_to_rc "${HOME}/.bash_profile" || true
            elif [ -f "${HOME}/.profile" ]; then
                append_path_to_rc "${HOME}/.profile" || true
            fi
            ;;
        *)
            if append_path_to_rc "${HOME}/.profile"; then
                UPDATED_RC="${HOME}/.profile"
            fi
            if [ -f "${HOME}/.bashrc" ] || command -v bash >/dev/null 2>&1; then
                if append_path_to_rc "${HOME}/.bashrc"; then
                    UPDATED_RC="${HOME}/.bashrc"
                fi
            fi
            ;;
    esac
}

validate_inputs

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/won_install_XXXXXX")"
trap 'rm -rf "${TMP_DIR}"' EXIT

if [ "${FORCE_SOURCE}" -eq 1 ]; then
    install_from_source "${SRC_DIR}"
elif [ -z "${VERSION}" ] && [ -z "${WON_RELEASE_BASE_URL:-}" ] && [ -f "$0" ]; then
    SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
    if [ -f "${SCRIPT_DIR}/bootstrap/seed/wonc.won.c" ]; then
        install_from_source "${SCRIPT_DIR}"
    elif ! try_install_prebuilt; then
        echo "==> No prebuilt binary available for $(detect_target); falling back to cold C11 seed bootstrap..."
        if ! command -v git >/dev/null 2>&1; then
            echo "install.sh error: git is required for source fallback" >&2
            exit 1
        fi
        git clone --depth 1 "https://github.com/${REPO}.git" "${TMP_DIR}/src"
        install_from_source "${TMP_DIR}/src"
    fi
else
    if ! try_install_prebuilt; then
        if [ -n "${VERSION}" ] && [ "${VERSION}" != "latest" ]; then
            echo "install.sh error: prebuilt release for pinned version '${VERSION}' ($(detect_target)) could not be downloaded/verified; refusing silent fallback to unpinned main branch" >&2
            exit 1
        fi
        echo "==> No prebuilt binary found for $(detect_target); falling back to cold C11 seed bootstrap..."
        if ! command -v git >/dev/null 2>&1; then
            echo "install.sh error: git is required for source fallback" >&2
            exit 1
        fi
        git clone --depth 1 "https://github.com/${REPO}.git" "${TMP_DIR}/src"
        install_from_source "${TMP_DIR}/src"
    fi
fi

echo "==> [3/3] Installed WON toolchain to ${PREFIX}"
echo "    wonc: ${PREFIX}/bin/wonc"
echo "    won : ${PREFIX}/bin/won"
echo "    std : ${PREFIX}/std"

if [ "${DO_VERIFY}" -eq 1 ]; then
    WON_HOME="${PREFIX}" WONC_BIN="${PREFIX}/bin/wonc" "${PREFIX}/bin/won" version --format=json
    WON_HOME="${PREFIX}" WONC_BIN="${PREFIX}/bin/wonc" "${PREFIX}/bin/won" doctor --format=json
fi

LINKED_DIR=""
UPDATED_RC=""
if [ "${NO_MODIFY_PATH}" -ne 1 ] && [ "${CUSTOM_PREFIX}" -eq 0 ]; then
    configure_path_and_symlinks
fi

if [ "${NO_INTEGRATIONS}" -ne 1 ] && [ "${CUSTOM_PREFIX}" -eq 0 ] && [ "${CI:-}" != "true" ]; then
    if command -v bash >/dev/null 2>&1; then
        if [ -f "${PREFIX}/share/won/editors/install-editors.sh" ]; then
            echo "==> Configuring detected code editors (VS Code, Zed, Neovim, Helix, Emacs, Sublime, JetBrains)..."
            bash "${PREFIX}/share/won/editors/install-editors.sh" || true
        fi
        if [ -f "${PREFIX}/share/won/os-integration/install-os.sh" ]; then
            echo "==> Registering native OS .won file icons & associations..."
            bash "${PREFIX}/share/won/os-integration/install-os.sh" || true
        fi
    fi
fi

echo ""
if [ -n "${LINKED_DIR}" ]; then
    echo "Ready to use immediately (symlinked into ${LINKED_DIR}):"
    echo "    won version && won doctor"
    if [ -n "${UPDATED_RC}" ]; then
        echo "Also persisted WON_HOME & PATH in ${UPDATED_RC}."
    fi
elif [ -n "${UPDATED_RC}" ]; then
    echo "Added WON to ${UPDATED_RC}. Reload your shell or run:"
    echo "    source \"${UPDATED_RC}\" && won version"
else
    echo "Add WON to your PATH:"
    echo "    export WON_HOME=\"${PREFIX}\""
    echo "    export PATH=\"${PREFIX}/bin:\$PATH\""
fi
