# WON Self-Hosting — Prerequisite Matrix (WP0)

Evaluated against live `compiler/poc/` at `545d9684cededd12fb7be103d063ccb882a067fa`.

| # | Capability (Spec §3 / Prompt §5) | Current Live Status | Evidence / Exact Gap |
|---:|---|---|---|
| 5.1 | **String & text processing** (`String`, `&str`, UTF-8, `.split()`, interpolation, hashing) | Implemented but incomplete | Owned `String` + `&str` runtime & Drop exist in `c11`; UTF-8 validation, `.split()`, string hashing, and `InterpolatedStringExpr` in `backend_caps.go` need completion. |
| 5.2 | **Dynamic collections (`Vec[T]`)** | Not implemented | No `std/collections/vec.won`; generic `struct` + `impl` + heap alloc/Drop/ZST support gated in `backend_caps.go` & `declarations.go:81`. |
| 5.3 | **Associative maps (`HashMap[K, V]`)** | Not implemented | No `std/collections/hashmap.won`; depends on generic `struct`/`impl`/`Vec[T]` and closed built-in key hashing (`String`, `&str`, ints). |
| 5.4 | **Nominal aggregates (`struct`, `enum`)** | Implemented in Frontend/TIR/C11, gated in `backend_caps` | Parser, checker, `tir/lower`, and `c11/emitter.go` (`OpAggregateConstruct`, `OpExtract`, `_Static_assert` layouts) exist; explicitly gated in `declarations.go:81` and `backend_caps.go:35-43`. |
| 5.5 | **Pattern matching (`match`)** | Implemented in Frontend/TIR/C11, gated in `backend_caps` | Exhaustiveness in `checker/patterns.go`; lowering in `tir/lower`; gated at `backend_caps.go`. |
| 5.6a | **Recursion & functions** | Already implemented and independently verified | Direct/mutual recursion & generic function monomorphization verified across 3 targets (`47830910804`). |
| 5.6b | **Lexical closures** | Requires architecture decision | Parser has closure stub or deferred closure semantics (`WON-SEM-010`); no accepted closure capture/Drop/ABI design. Must propose design for owner approval and keep visible. |
| 5.7 | **Generics & specialization** | Implemented but incomplete | Generic functions monomorphized in `tir/lower` (`5821b87`); generic `struct`/`enum`/`impl` method monomorphization gated with `struct`/`enum` in `backend_caps.go`. |
| 5.8 | **File I/O & filesystem** | Not implemented | No `std/io/` (`read_file`, `write_file`, `mkdir_all`, `read_dir`, `stat`, canonical path) using native C shims/FFI. |
| 5.9 | **Process execution** | Not implemented | No `std/process/` (`posix_spawn`/fork+execvp wrapper capturing stdout/stderr/exit without shell injection). |
| 5.10 | **Structured diagnostics & JSON** | Implemented in `wonc0` Go, not in WON `std/` | `wonc0` has `diagnostic.Report` & `wonc query`; `std/json/` + WON diagnostic builder needed for `wonc1`. |
| 5.11 | **Error handling (`Result`, `Option`, `?`)** | Implemented in Frontend, gated in `backend_caps` | `Some`/`Ok`/`Err`/`?` type-checked (`option_result_try.won`), gated in `checker/expressions.go:1236-1240` & `backend_caps.go`. |
| 5.12 | **Modules & namespaces** | Already implemented and independently verified | Multi-file `internal/module/loader.go` (`import`, `from ... import`, `pub`, cycle detection) verified (`2d19a31`, `47830910804`). Needs `struct`/`enum` visibility across modules too. |
| 5.13 | **Memory arenas** *(Recommended)* | Recommended rather than mandatory | Evaluate `std/` arena after `Vec[T]` and `String` are proven sound. |
| 5.14 | **C interoperability** | Already implemented and independently verified | Target-aware `clang` AST bindgen + `FFIContractCatalog` sidecar (`zlib`, `sqlite3`) verified (`47830910804`); extend for libc / POSIX shims needed by `std/`. |
