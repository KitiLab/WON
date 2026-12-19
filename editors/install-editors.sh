#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
MODE="install"
DRY_RUN=0

for arg in "$@"; do
  case "$arg" in
    --uninstall) MODE="uninstall" ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      echo "Usage: $0 [--uninstall] [--dry-run]"
      echo "Automatically detects installed editors (VS Code, Cursor, VSCodium, Zed, Neovim, Helix, Emacs, Sublime Text, JetBrains) and installs/removes WON integrations."
      exit 0
      ;;
  esac
done

run_cmd() {
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

INSTALLED_COUNT=0

# 1. VS Code family (VS Code, Insiders, VSCodium, Cursor) — prefer CLI --install-extension so extensions.json is registered
VSCODE_EXT_DIR_NAME="kitilab.won-language-4.6.0"
VSCODE_EXT_PUB_ID="kitilab.won-language"
VSCODE_VSIX="$SCRIPT_DIR/vscode/dist/kitilab.won-language-4.6.0.vsix"

install_vscode_cli() {
  local cli="$1"
  local ext_dir="$2"
  local label="$3"
  local symlink_target="$ext_dir/$VSCODE_EXT_DIR_NAME"

  if command -v "$cli" >/dev/null 2>&1 && [ -f "$VSCODE_VSIX" ]; then
    if [ "$MODE" = "install" ]; then
      if [ -L "$symlink_target" ]; then
        run_cmd rm -f "$symlink_target"
      fi
      run_cmd "$cli" --install-extension "$VSCODE_VSIX" --force
      echo "[WON] Installed $label extension via VSIX ($cli)"
      INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
    else
      run_cmd "$cli" --uninstall-extension "$VSCODE_EXT_PUB_ID" || true
      [ -L "$symlink_target" ] && run_cmd rm -f "$symlink_target"
      echo "[WON] Removed $label extension ($cli)"
    fi
    return 0
  fi

  local parent
  parent="$(dirname "$ext_dir")"
  if [ -d "$parent" ] || [ -d "$ext_dir" ]; then
    if [ "$MODE" = "install" ]; then
      run_cmd mkdir -p "$ext_dir"
      run_cmd ln -sfn "$SCRIPT_DIR/vscode" "$symlink_target"
      echo "[WON] Linked $label extension -> $symlink_target"
      INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
    else
      if [ -L "$symlink_target" ] || [ -d "$symlink_target" ]; then
        run_cmd rm -rf "$symlink_target"
        echo "[WON] Removed $label extension -> $symlink_target"
      fi
    fi
  fi
}

install_vscode_cli "code" "$HOME/.vscode/extensions" "VS Code"
install_vscode_cli "code-insiders" "$HOME/.vscode-insiders/extensions" "VS Code Insiders"
install_vscode_cli "codium" "$HOME/.vscode-oss/extensions" "VSCodium"
install_vscode_cli "cursor" "$HOME/.cursor/extensions" "Cursor"

# 2. Zed
ZED_EXT_DIR=""
if [ "$(uname -s)" = "Darwin" ] && [ -d "$HOME/Library/Application Support/Zed" ]; then
  ZED_EXT_DIR="$HOME/Library/Application Support/Zed/extensions/installed/won"
elif [ -d "${XDG_DATA_HOME:-$HOME/.local/share}/zed" ] || command -v zed >/dev/null 2>&1; then
  ZED_EXT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/zed/extensions/installed/won"
fi

if [ -n "$ZED_EXT_DIR" ]; then
  if [ "$MODE" = "install" ]; then
    if [ -L "$ZED_EXT_DIR" ]; then
      run_cmd rm -f "$ZED_EXT_DIR"
    fi
    echo "[WON] Zed detected: open Extensions (Ctrl+Shift+X) -> Install Dev Extension -> $SCRIPT_DIR/zed"
    INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
  else
    { [ -L "$ZED_EXT_DIR" ] || [ -e "$ZED_EXT_DIR" ]; } && run_cmd rm -rf "$ZED_EXT_DIR" && echo "[WON] Removed Zed extension -> $ZED_EXT_DIR"
  fi
fi

# 3. Neovim
NVIM_PACK_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/pack/won/start/won.nvim"
if command -v nvim >/dev/null 2>&1 || [ -d "${XDG_CONFIG_HOME:-$HOME/.config}/nvim" ]; then
  if [ "$MODE" = "install" ]; then
    run_cmd mkdir -p "$(dirname "$NVIM_PACK_DIR")"
    run_cmd ln -sfn "$SCRIPT_DIR/neovim" "$NVIM_PACK_DIR"
    echo "[WON] Linked Neovim plugin -> $NVIM_PACK_DIR"
    INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
  else
    { [ -L "$NVIM_PACK_DIR" ] || [ -e "$NVIM_PACK_DIR" ]; } && run_cmd rm -rf "$NVIM_PACK_DIR" && echo "[WON] Removed Neovim plugin -> $NVIM_PACK_DIR"
  fi
fi

# 4. Helix
HELIX_CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/helix"
if command -v hx >/dev/null 2>&1 || [ -d "$HELIX_CONF_DIR" ]; then
  if [ "$MODE" = "install" ]; then
    run_cmd mkdir -p "$HELIX_CONF_DIR"
    if [ ! -f "$HELIX_CONF_DIR/languages.toml" ]; then
      run_cmd cp "$SCRIPT_DIR/helix/languages.toml" "$HELIX_CONF_DIR/languages.toml"
      echo "[WON] Installed Helix languages.toml -> $HELIX_CONF_DIR/languages.toml"
      INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
    elif ! grep -q "won-lsp" "$HELIX_CONF_DIR/languages.toml" 2>/dev/null; then
      if [ "$DRY_RUN" -eq 1 ]; then
        echo "[dry-run] Append $SCRIPT_DIR/helix/languages.toml to $HELIX_CONF_DIR/languages.toml"
      else
        printf "\n" >> "$HELIX_CONF_DIR/languages.toml"
        cat "$SCRIPT_DIR/helix/languages.toml" >> "$HELIX_CONF_DIR/languages.toml"
      fi
      echo "[WON] Appended WON config -> $HELIX_CONF_DIR/languages.toml"
      INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
    else
      echo "[WON] Helix languages.toml already configured for won-lsp"
    fi
  fi
fi

# 5. Emacs
EMACS_LISP_DIR="$HOME/.emacs.d/lisp"
if command -v emacs >/dev/null 2>&1 || [ -d "$HOME/.emacs.d" ]; then
  if [ "$MODE" = "install" ]; then
    run_cmd mkdir -p "$EMACS_LISP_DIR"
    run_cmd cp "$SCRIPT_DIR/emacs/won-mode.el" "$EMACS_LISP_DIR/won-mode.el"
    echo "[WON] Installed Emacs mode -> $EMACS_LISP_DIR/won-mode.el"
    echo "      Add to ~/.emacs.d/init.el: (add-to-list 'load-path \"~/.emacs.d/lisp\") (require 'won-mode)"
    INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
  else
    [ -f "$EMACS_LISP_DIR/won-mode.el" ] && run_cmd rm -f "$EMACS_LISP_DIR/won-mode.el" && echo "[WON] Removed Emacs mode"
  fi
fi

# 6. Sublime Text
SUBLIME_USER_DIR=""
if [ "$(uname -s)" = "Darwin" ] && [ -d "$HOME/Library/Application Support/Sublime Text/Packages/User" ]; then
  SUBLIME_USER_DIR="$HOME/Library/Application Support/Sublime Text/Packages/User"
elif [ -d "${XDG_CONFIG_HOME:-$HOME/.config}/sublime-text/Packages/User" ]; then
  SUBLIME_USER_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/sublime-text/Packages/User"
fi

if [ -n "$SUBLIME_USER_DIR" ]; then
  if [ "$MODE" = "install" ]; then
    run_cmd cp "$SCRIPT_DIR/sublime/WON.sublime-syntax" "$SUBLIME_USER_DIR/"
    run_cmd cp "$SCRIPT_DIR/sublime/WON.sublime-build" "$SUBLIME_USER_DIR/"
    run_cmd cp "$SCRIPT_DIR/sublime/LSP-won.sublime-settings" "$SUBLIME_USER_DIR/"
    echo "[WON] Installed Sublime Text syntax, build, and LSP config -> $SUBLIME_USER_DIR"
    INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
  else
    run_cmd rm -f "$SUBLIME_USER_DIR/WON.sublime-syntax" "$SUBLIME_USER_DIR/WON.sublime-build" "$SUBLIME_USER_DIR/LSP-won.sublime-settings"
    echo "[WON] Removed Sublime Text WON files"
  fi
fi

# 7. JetBrains IDEs
JB_BASE=""
if [ "$(uname -s)" = "Darwin" ]; then
  JB_BASE="$HOME/Library/Application Support/JetBrains"
else
  JB_BASE="${XDG_CONFIG_HOME:-$HOME/.config}/JetBrains"
fi
if [ -d "$JB_BASE" ]; then
  for ide_dir in "$JB_BASE"/*; do
    [ -d "$ide_dir" ] || continue
    if [ "$MODE" = "install" ]; then
      run_cmd mkdir -p "$ide_dir/filetypes" "$ide_dir/colors"
      run_cmd cp "$SCRIPT_DIR/jetbrains/filetypes/WON.xml" "$ide_dir/filetypes/WON.xml"
      run_cmd cp "$SCRIPT_DIR/jetbrains/settings/won-jetbrains-mono.icls" "$ide_dir/colors/won-jetbrains-mono.icls"
      echo "[WON] Installed JetBrains file type & scheme -> $ide_dir"
      INSTALLED_COUNT=$((INSTALLED_COUNT + 1))
    else
      run_cmd rm -f "$ide_dir/filetypes/WON.xml" "$ide_dir/colors/won-jetbrains-mono.icls"
    fi
  done
fi

echo "[WON] Editor auto-setup ($MODE) complete (targets processed: $INSTALLED_COUNT)."
