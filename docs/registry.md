# WON Sparse Package Registry

WON `v3.0.0` supports a **zero-server GitHub-hosted sparse package index** (modeled after Cargo's sparse index) with SemVer resolution and FIPS 180-4 SHA-256 integrity pinning in `won.lock`.

## Index Layout

```text
registry/
└── index/
    └── <package>.json
```

Each package index entry is a deterministic JSON record:

```json
{"name":"mathlib","vers":"1.2.0","edition":"2026","cksum":"<sha256>","yanked":false}
```

## CLI Workflow

```bash
# Publish a package's manifest + src/main.won checksum into a sparse index
won publish --dir=./my_pkg --registry=./registry

# Resolve a SemVer constraint (^1.0.0) from the sparse registry and pin into won.lock
won add mathlib@^1.0.0 --registry=./registry

# Verify lockfile integrity hashes
won update
```

## Editor Support (`won lsp`)

WON ships a native zero-Python Language Server (`won lsp`) supporting `publishDiagnostics`, `documentSymbol`, `hover`, `textDocument/definition`, `textDocument/completion`, and `textDocument/codeAction`, alongside the VS Code extension in `editors/vscode/`.
