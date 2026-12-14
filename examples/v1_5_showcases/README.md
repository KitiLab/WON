# WON v1.5 Flagship Showcase Applications

> **Status**: `IMPLEMENTED` (`v1.5`)

Three end-to-end production-pattern applications demonstrating WON's core pillars:

1. **[01_http_sqlite_service](01_http_sqlite_service/main.won)**: Concurrent HTTP/1.1 + SQLite JSON REST service (`std::net::http`, `std::json`, `bindings::sqlite`, `std::sync`).
2. **[02_sandboxed_ai_tool_runner](02_sandboxed_ai_tool_runner/main.won)**: OS-sandboxed AI tool-call executor (`std::security::sandbox`, `std::json`, capability-hardened execution).
3. **[03_won_python_zerocopy_pipeline](03_won_python_zerocopy_pipeline/main.won)**: WON + zero-copy embedded CPython numerical pipeline (`std::python::cpython`, `PyMemoryView_FromMemory`, zero IPC serialization, NumPy-compatible buffer handoff).
