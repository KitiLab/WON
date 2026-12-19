# Editors, IDEs & AI Agent Integration (`won lsp`, `won mcp`, `tree-sitter-won`)

WON ships three shared native developer-experience engines directly inside the `won` toolchain:

1. **`won lsp`** — Native Language Server Protocol engine delivering live diagnostics, hover, go-to-definition, document symbols, completions, and build/run/seal commands across **7 major editor families**.
2. **`won mcp`** — Native stdio JSON-RPC 2.0 Model Context Protocol server giving AI coding agents (Claude, Gemini, Cursor, Zed) live compiler-backed tools (`won_stdlib_lookup`, `won_check`, `won_seal_audit`, `won_test_snippet`).
3. **`editors/tree-sitter-won/`** — Standalone Tree-sitter grammar (`grammar.js`, `queries/highlights.scm`, `queries/indents.scm`) for Zed, Neovim, and Helix.

## Automatic Setup (`install.sh` & `install-editors.sh`)

Running `install.sh` automatically detects and configures your installed editors. You can also run or re-run `editors/install-editors.sh` standalone at any time:

```bash
bash editors/install-editors.sh
```

Preview or remove cleanly:

```bash
bash editors/install-editors.sh --dry-run
bash editors/install-editors.sh --uninstall
```

---

## Supported Editors Matrix

| Editor | Directory | Syntax / Grammar | Native `won lsp` | Build / Seal Workflows | `.won` Icons |
|---|---|---|---|---|---|
| **VS Code / Cursor / VSCodium** | `editors/vscode/` | Full `4.6.Z` TextMate | Zero-dep stdio client + auto toolchain detect | Build, Run, `--seal-caps`, Audit + Snippets | Built-in `.won` File Icon Theme + `.vsix` |
| **Zed** | `editors/zed/` + `editors/tree-sitter-won/` | Tree-sitter grammar & queries (`highlights`, `indents`, `outline`, `brackets`) | Rust WASM extension (`won lsp`) | `tasks.json` Build, Run, Seal, Audit | — |
| **Neovim** | `editors/neovim/` + `editors/tree-sitter-won/` | `syntax/won.vim` + `tree-sitter-won` | Built-in `vim.lsp.start` | `:WonBuild`, `:WonRun`, `:WonSeal`, `:WonAudit` | — |
| **Helix** | `editors/helix/` + `editors/tree-sitter-won/` | `languages.toml` + `tree-sitter-won` | Native `won-lsp` | External commands | — |
| **Emacs** | `editors/emacs/` | `won-mode.el` font-lock | Automatic `eglot` registration | `M-x won-build-current-file`, `won-run-current-file` | — |
| **Sublime Text** | `editors/sublime/` | `WON.sublime-syntax` | `LSP-won.sublime-settings` | `WON.sublime-build` (Build, Run, Seal, Audit) | — |
| **JetBrains IDEs** | `editors/jetbrains/` | Custom `WON.xml` + TextMate bundle | LSP4IJ (`won lsp`) | External tools | 16×16 light/dark SVGs + `JetBrains Mono` `.icls` |

---

## Connecting AI Agents via Native `won mcp`

Register `won mcp` in Cursor, Claude Desktop, Claude Code, Gemini CLI, or Zed MCP settings:

```json
{
  "mcpServers": {
    "won": {
      "command": "won",
      "args": ["mcp"]
    }
  }
}
```

Exposed MCP tools:
- `won_stdlib_lookup`: Query any of the 59 standard library modules and 508 public functions directly from the installed `WON_HOME/std`.
- `won_check`: Run the real `wonc` typechecker and NLL borrow checker on a file or snippet and return structured diagnostics.
- `won_seal_audit`: Run `wonc audit` to inspect required OS capabilities (`fs_read`, `net`, `crypto`, `process`, etc.) before `--seal-caps`.
- `won_test_snippet`: Compile and run an isolated WON snippet with a 5-second timeout and automatic temp-file cleanup.

---

## Visual Studio Code / Cursor / VSCodium (Packaged `.vsix`)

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

## Zed & `tree-sitter-won`

`install-editors.sh` links `editors/zed/` into Zed's installed extensions directory automatically. To load it as a live dev extension with full `tree-sitter-won` syntax highlighting:

1. Open Zed → Command Palette → **zed: install dev extension** → select `editors/zed/`.
2. See `editors/zed/README.md` for `tasks.json` Build, Run, `--seal-caps`, and Audit workflows.
3. The standalone Tree-sitter grammar lives in `editors/tree-sitter-won/` (`package.json`, `grammar.js`, `queries/highlights.scm`, `queries/indents.scm`).

---

## Neovim, Helix, Emacs, Sublime Text & JetBrains

- **Neovim**: Auto-linked into `~/.local/share/nvim/site/pack/won/start/won.nvim` by `install-editors.sh`. Call `require("won").setup()` in `init.lua` to enable `:WonBuild`, `:WonRun`, `:WonSeal`, and `:WonAudit`.
- **Helix**: Appended automatically into `~/.config/helix/languages.toml`.
- **Emacs**: Auto-linked to `~/.emacs.d/lisp/won-mode.el`. Add `(add-to-list 'load-path "~/.emacs.d/lisp")` and `(require 'won-mode)` to `init.el`.
- **Sublime Text**: Symlinked into `Packages/User/` (`WON.sublime-syntax`, `WON.sublime-build`, `LSP-won.sublime-settings`).
- **JetBrains IDEs**: Import `editors/vscode` under **Settings → Editor → TextMate Bundles** and `editors/jetbrains/settings/won-jetbrains-mono.icls` under **Editor → Color Scheme**.

For native Ubuntu/Linux file-manager icons and macOS Finder UTI integration, see [Native OS File-System Integration](os-integration.md).
