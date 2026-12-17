# WON Developer & Verification Tools

All scripts in `tools/` support CI verification, release packaging, documentation syncing, and developer workflows. The WON compiler (`wonc`) and unified CLI (`won`) are 100% self-hosted in WON with zero Python or Go runtime dependencies.

| Tool | Purpose |
|---|---|
| `verify_all.sh` | Full 8-gate Go-free verification suite (cold C11 seed bootstrap, Stage 2 == Stage 3 C11 & KATS convergence, golden tests, ASan/UBSan/TSan, CLI/LSP/AI loop, fuzzing, release bundle, embedded Python). |
| `run_golden_tests.py` | Runs the 29 golden test suites under `tests/golden/` (default KATS native + `--asan` for ASan/UBSan). |
| `run_selfhosted_tests.py` | Runs self-hosted compiler, ownership/borrow, and negative diagnostic regressions. |
| `test_native_won_cli.py` | Verifies the zero-Python/zero-Go native `won` binary (`version`, `doctor`, `new`, `check`, `run`, `fmt`, `query`, `fix`, `rpc`, `lsp`, and AI guide). |
| `test_won_cli.py` | Verifies the `tools/won` CLI wrapper, project templates, LSP, and debugger hooks. |
| `test_v1_5_release.py` | Verifies v1.5 showcases and quick fair benchmark smoke tests. |
| `test_v2_0_ecosystem.py` | Verifies package manifest/lockfile, Arrow C Data, `.pyi` stub generation, and C++/Rust bridge adapters. |
| `package_release.py` | Packages and verifies isolated standalone release tarballs (`won-<version>-<target>.tar.gz`). |
| `check_markdown_links.py` | Validates all relative Markdown links across the repository. |
| `sync_docs_site.py` | Syncs `std/README.md` and `benchmarks/v1_5_suite/REPORT.md` into `docs/` for MkDocs Material. |
| `pyi_stub_gen.py` | Generates Python `.pyi` type stubs for WON FFI exports. |
| `won` / `won_cli/` | Reference Python CLI harness used by CI templates and cross-checks. |
