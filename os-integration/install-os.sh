#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

case "$(uname -s)" in
  Linux)
    exec bash "$SCRIPT_DIR/linux/install-linux-mime.sh" "$@"
    ;;
  Darwin)
    exec bash "$SCRIPT_DIR/macos/install-macos-finder.sh" "$@"
    ;;
  *)
    echo "[WON] OS file-system integration supports Linux and macOS only (detected: $(uname -s))." >&2
    exit 1
    ;;
esac
