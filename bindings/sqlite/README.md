# Official SQLite3 Binding (`bindings/sqlite`)

> **Status**: `IMPLEMENTED` (`v1.3`)  
> **Runtime Header**: `std/runtime/won_sqlite_rt.h`  
> **Safe Wrapper**: `bindings/sqlite/sqlite.won`  
> **Contract**: `bindings/sqlite/generated/sqlite_binding.json`

## Modes

- **Default (`dlopen`)**: Loads host `libsqlite3.so.0` / `libsqlite3.so` (Linux) or `libsqlite3.dylib` (macOS) in-process with zero extra linker flags.
- **Direct (`-DWON_SQLITE_DIRECT -lsqlite3`)**: Includes `<sqlite3.h>` and links `libsqlite3` directly.

## Ownership & Thread-Safety Contracts

- `Database` (`sqlite3 *`): `opaque_handle` released automatically via `impl Drop` (`won_sqlite_close`). Opened with `SQLITE_OPEN_FULLMUTEX` (serialized thread-safe).
- `Statement` (`sqlite3_stmt *`): `opaque_handle` released automatically via `impl Drop` (`won_sqlite_finalize`). Not shared across threads (`unsync`).
- `col_text`: copies UTF-8 bytes into an owned `String` (automatic LIFO `Drop`).
