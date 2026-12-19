# Editors & IDEs (Universal `won lsp` Ecosystem)

WON treats the native **`won lsp`** language server as the single shared intelligence engine across every editor — delivering live diagnostics, hover, go-to-definition, document symbols, completions, and build/run/seal commands across **7 major editor families**.

## One-Command Auto-Setup (Detects Installed Editors)

Run `editors/install-editors.sh` to automatically detect installed editors (VS Code, VS Code Insiders, VSCodium, Cursor, Zed, Neovim, Helix, Emacs, Sublime Text, and JetBrains IDEs) and link/install WON support in one step:

```bash
bash editors/install-editors.sh
```

Preview or remove cleanly at any time:

```bash
bash editors/install-editors.sh --dry-run
bash editors/install-editors.sh --uninstall
```

---

## Supported Editors Matrix

| Editor | Directory | Syntax | Native `won lsp` | Build / Seal Workflows | `.won` Icons |
|---|---|---|---|---|---|
| **VS Code / Cursor / VSCodium** | `editors/vscode/` | Full `4.6.A` TextMate | Zero-dep stdio client + auto toolchain detect | Build, Run, `--seal-caps`, Audit + Snippets | Built-in `.won` File Icon Theme + `.vsix` |
| **Zed** | `editors/zed/` | Tree-sitter queries (`highlights`, `indents`, `outline`, `brackets`) | Rust WASM extension (`won lsp`) | `tasks.json` Build, Run, Seal, Audit | — |
| **Neovim** | `editors/neovim/` | `syntax/won.vim` + `ftdetect` | Built-in `vim.lsp.start` | `:WonBuild`, `:WonRun`, `:WonSeal`, `:WonAudit` | — |
| **Helix** | `editors/helix/` | `languages.toml` | Native `won-lsp` | External commands | — |
| **Emacs** | `editors/emacs/` | `won-mode.el` font-lock | Automatic `eglot` registration | `M-x won-build-current-file`, `won-run-current-file` | — |
| **Sublime Text** | `editors/sublime/` | `WON.sublime-syntax` | `LSP-won.sublime-settings` | `WON.sublime-build` (Build, Run, Seal, Audit) | — |
| **JetBrains IDEs** | `editors/jetbrains/` | Custom `WON.xml` + TextMate bundle | LSP4IJ (`won lsp`) | External tools | 16×16 light/dark SVGs + `JetBrains Mono` `.icls` |

---

## Visual Studio Code (Packaged `.vsix`)

Install the pre-packaged `.vsix` directly:

```bash
code --install-extension editors/vscode/dist/kitilab.won-language-4.6.0.vsix
```

Or rebuild the `.vsix` anytime with zero npm dependencies:

```bash
python3 editors/vscode/build_vsix.py
```

Enable the `.won` file icon theme via **Command Palette → Preferences: File Icon Theme → WON File Icons**.

---

## Zed

Open Zed → Command Palette → **zed: install dev extension** → select `editors/zed/`. See `editors/zed/README.md` for `tasks.json` build/run/seal workflows.

---

## Neovim, Helix, Emacs, Sublime Text & JetBrains

- **Neovim**: Auto-linked into `~/.local/share/nvim/site/pack/won/start/won.nvim` by `install-editors.sh`. Call `require("won").setup()` in `init.lua` to enable `:WonBuild`, `:WonRun`, `:WonSeal`, and `:WonAudit`.
- **Helix**: Appended automatically into `~/.config/helix/languages.toml`.
- **Emacs**: Auto-linked to `~/.emacs.d/lisp/won-mode.el`. Add `(add-to-list 'load-path "~/.emacs.d/lisp")` and `(require 'won-mode)` to `init.el`.
- **Sublime Text**: Symlinked into `Packages/User/` (`WON.sublime-syntax`, `WON.sublime-build`, `LSP-won.sublime-settings`).
- **JetBrains IDEs**: Import `editors/vscode` under **Settings → Editor → TextMate Bundles** and `editors/jetbrains/settings/won-jetbrains-mono.icls` under **Editor → Color Scheme**.

For native Ubuntu/Linux file-manager icons and macOS Finder UTI integration, see [Native OS File-System Integration](os-integration.md).
