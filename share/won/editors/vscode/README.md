# WON Programming Language for VS Code (`v4.6.0` / `4.6.A`)

Official Visual Studio Code extension for the **WON Programming Language** (`Edition 2026`).

## Features

- **`.won` File Icon Theme (`WON File Icons`)**: Dedicated light and dark `.won` file icons in Explorer and editor tabs.
- **Full `4.6.A` Syntax Highlighting**: Covers `const`, `type`, `fn`, `pub`, `struct`, `enum`, `trait`, `impl`, `let`, `var`, `mut`, `match`, `unsafe:`, `f"..."` interpolation expressions, `#import <...>`, `@attributes`, operators (`->`, `=>`, `::`), and all 55-module stdlib types (`SecretVault`, `DequeI64`, `MinHeapI64`, `HashSetI64`, `BitSet`, `BufWriter`, `String`, `Vec`, `HashMap`, `Option`, `Result`).
- **Native `won lsp` Integration**: Zero-dependency stdio JSON-RPC client providing live diagnostics, hover, go-to-definition, document symbols, and completions (`.` and `:` triggers).

## Local Installation

```bash
mkdir -p "$HOME/.vscode/extensions"
ln -sfn "$PWD" "$HOME/.vscode/extensions/kitilab.won-language-4.6.0"
```

Reload VS Code, then open Command Palette → **Preferences: File Icon Theme** → **WON File Icons**.
