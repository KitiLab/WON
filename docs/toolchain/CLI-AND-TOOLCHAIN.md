# WON Unified CLI, JSON-RPC, LSP, Debugger & Profiler Architecture

Schema Version: `won.cli/v1`
Implementation: `tools/won`, `tools/won_cli/`, `compiler/wonc/`

## 1. Unified CLI Commands

| Command | Purpose | Backing Mechanism |
| :--- | :--- | :--- |
| `won new <dir> [--template ...]` | Scaffold project (`won.toml`, `AGENTS.md`, `src/`, `tests/`) | `cli.py` + `manifest.py` |
| `won check [--format=json]` | Lex, parse, semantic safety & TIR verify | Native `wonc check` |
| `won build [--release|--debug|--target ...|--emit-c]` | Compile WON -> TIR -> C11 -> GCC/Clang | Native `wonc build` |
| `won run [entry.won]` | Build to temp dir and execute native binary | `wonc build` + child exec |
| `won test [--filter ...|--format=json]` | Build & run all `tests/*.won` checking exit codes | `wonc build` + child exec |
| `won fmt [--check]` | Idempotent 4-space LF formatter | `formatter.py` |
| `won add <dep>[=ver] [--native <lib>]` | Update `won.toml` manifest dependencies | `manifest.py` |
| `won inspect [file.won]` | AST/Checker/TIR symbol & count JSON facts | Native `wonc inspect` |
| `won query <file.won> <sym>` | Symbol definition + reference query | `ai_context.py` + `wonc` |
| `won rpc` | Offline JSON-RPC 2.0 stdio query server | `ai_context.py` |
| `won explain <code>` | Diagnostic rule, examples, spec reference | `explain_fix.py` |
| `won fix [--dry-run|--apply]` | Conservative span-verified auto-fixes + recheck | `explain_fix.py` |
| `won lsp` | Stdio LSP 3.17 server (`initialize`, `didOpen`, `documentSymbol`, `hover`, `formatting`, `shutdown`, `exit`) | `lsp_debug_prof.py` |
| `won debug [--batch]` | Build `-g -O0` DWARF + `lldb`/`gdb` adapter | `lsp_debug_prof.py` |
| `won profile [--format=json]` | Build `-O3`, timed runs + child max RSS | `lsp_debug_prof.py` |
| `won doctor`, `won version` | Environment & toolchain health check | `cli.py` |

## 2. Offline JSON-RPC 2.0 Protocol (`won rpc`)

Newline-delimited JSON-RPC 2.0 over stdin/stdout supporting `won/version`, `won/inspect`, `won/query`, `won/context`, `won/shutdown`. Vendor-neutral and zero network dependency.
