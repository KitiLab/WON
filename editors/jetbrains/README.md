# WON Programming Language for JetBrains IDEs (`v4.6.0` / `4.6.A`)

Ready-to-import JetBrains IDE configuration for `.won` files (IntelliJ IDEA, CLion, PyCharm, Fleet, and WebStorm).

## Included Assets

- `filetypes/WON.xml` — Custom FileType mapping `*.won` with all `4.6.A` keywords, primitive types, 55-module stdlib types, `//` line comments, and bracket pairs.
- `icons/won.svg` & `icons/won_dark.svg` — 16×16 light and dark `.won` file icons matching JetBrains UI guidelines.
- `settings/won-jetbrains-mono.icls` — WON KATS editor color scheme preconfigured for **`JetBrains Mono`** (13pt, ligatures enabled).

## Setup

### 1. Syntax Highlighting (TextMate Bundle — Recommended)

1. Open **Settings → Editor → TextMate Bundles**.
2. Click **`+`** and select `editors/vscode/` from your WON repository.
3. Click **Apply** to enable full `4.6.A` syntax highlighting (including `f"..."` interpolation, `const`, `impl`, `match`, and `unsafe:`).

*(Alternatively, copy `filetypes/WON.xml` into your JetBrains config `filetypes/` directory if you prefer a built-in custom file type.)*

### 2. Import `JetBrains Mono` Color Scheme

1. Open **Settings → Editor → Color Scheme** → gear icon → **Import Scheme...**
2. Select `settings/won-jetbrains-mono.icls` and click **OK**.

### 3. Native `won lsp` via LSP4IJ (Optional)

1. Install **LSP4IJ** from the JetBrains Marketplace.
2. Open **Settings → Languages & Frameworks → Language Servers → `+`**.
3. Set **Name** = `WON Native LSP`, **Command** = `won lsp`, and map `*.won` → Language ID `won`.
