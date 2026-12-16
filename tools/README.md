# Development Tools

Developer utilities, verification harnesses, release packaging, and documentation sync scripts for the WON compiler and toolchain.

## Primary Verification & Release Scripts

| Script | Purpose |
|---|---|
| `verify_all.sh` | Runs all 8 Go-free CI verification gates (cold C11 seed bootstrap + Stage 2 == Stage 3 convergence, 29/29 golden suites with native + ASan/UBSan, self-hosted suite, native `won` CLI, Markdown links, fuzzing/TSan, release bundle, embedded Python). |
| `run_golden_tests.py` | Runs the 29 golden test suites under `tests/golden/` (supports `--asan` for ASan+UBSan). |
| `run_selfhosted_tests.py` | Runs self-hosted compiler regression tests. |
| `test_native_won_cli.py` / `test_won_cli.py` | Verifies the native `won` CLI, LSP, formatter, and AI diagnostic/fix loop. |
| `package_release.py` | Packages and verifies standalone release bundles (`wonc`, `won`, `std/`). |
| `check_markdown_links.py` | Validates all relative Markdown links across the repository (`0 broken links` gate). |
| `sync_docs_site.py` | Syncs `std/README.md` and `benchmarks/v1_5_suite/REPORT.md` into `docs/` for MkDocs. |
| `diff_harness.py` | Differential test harness comparing compiler stages and backends. |

## Additional & Legacy Utilities

- `test_native_stage1.py`, `test_native_stage2.py`, `test_native_stage3.py`: Stage-specific differential harnesses for `--backend=native` vs. `--backend=c11`.
- `test_v1_5_release.py`, `test_v2_0_ecosystem.py`: Release and ecosystem smoke tests invoked by `verify_all.sh`.
- `pyi_stub_gen.py`: Generates Python `.pyi` typing stubs for embedded Python / FFI modules.
- `bench_phase3.py`, `bench_v1.py`: Historical Phase 3 and v1.0 benchmark runners (current benchmarks live in `benchmarks/v1_5_suite/` and `benchmarks/v2_1_hpc/`).
