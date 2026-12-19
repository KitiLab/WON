# WON AI Agent & Developer Cookbook (`v4.6.0` / `4.6.A`)

This guide is the canonical reference for **human developers and AI coding agents** building production, zero-`unsafe` WON programs with the **55-module standard library**, **Silicon + Kernel Seal**, and machine-readable compiler tooling.

---

## 1. Essential Syntax & Borrow Rules (Read First)

| Concept | Correct WON Syntax | Common Pitfall to Avoid |
|---|---|---|
| Immutable binding | `let x = 42` | — |
| Mutable binding | `var x: i64 = 0` | Do **not** write `let mut x = 0` |
| Compile-time constant | `const MAX: i64 = 1024` | Always type-annotate top-level `const` |
| Boolean negation | `not ok` or `!ok` | Prefer `not ok` for Pythonic clarity |
| Unsigned literals | `(0 as u64)`, `(10 as u8)` | Do **not** write Rust suffixes like `0u64` or `10u8` |
| String literals | `"hello"` (`&str`) vs `string::string_from("hello")` (`String`) | Plain `"..."` keeps `{` literal; use `f"x={x}"` for interpolation |
| Reserved keywords | `from`, `import`, `var`, `let`, `const`, `fn`, `pub`, `struct`, `enum`, `match`, `impl` | Do **not** name parameters `from` |
| Borrow rule (`WON-MEM-004`) | `let n = d.head; vec::i64buf_set(&mut (d.buf), n, val)` | Do **not** mutably borrow `d` and read `d.head` in the same call expression |
| Owned `String` methods | `s.len()`, `s.append(&t)`, `s.to_lower()`, `s.find(&n)`, `s.eq(&b)`, `s.println()`, `s.release()` | Do **not** name a method `free` (collides with libc `free()` in `--backend-c`) |
| Optional `String` returns | Return `String` directly (empty on miss) or check `hex_is_valid` / `exists_s` | Use `Option[T]` for scalars (`Option[i64]`, `Option[bool]`, `Option[u8]`) |

---

## 2. Machine-Readable Compiler Workflow (For AI Agents)

Always run `wonc` with `--format=json` when iterating automatically, and inspect `wonc graph` before making structural refactors:

```bash
export WON_HOME="$PWD"
wonc check --format=json app.won
wonc audit app.won
wonc graph app.won
wonc build app.won -o app
wonc build --seal-caps app.won -o app_sealed
wonc build --backend-c --emit-c app.won -o app_c11
```

Verify memory safety and zero leaks under sanitizers:

```bash
cc -std=c11 -D_POSIX_C_SOURCE=200809L -Werror=implicit-function-declaration \
  -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer \
  -Istd/runtime app_c11.won.c -o app_asan -lm
ASAN_OPTIONS=detect_leaks=1 ./app_asan
```

---

## 3. Zero-`unsafe` 55-Module Quick Lookup

| Task | Import | Key Functions |
|---|---|---|
| Strings & methods | `std::strings::string` | `string_from`, `s.len()`, `s.append(&b)`, `s.trim()`, `s.to_lower()`, `s.to_upper()`, `s.find(&n)`, `s.slice(a, b)`, `s.eq(&b)`, `s.println()`, `s.release()` |
| Split / replace / lines | `std::text::strutil` | `replace_all`, `count_substr`, `split_count`, `split_at`, `line_count`, `line_at`, `pad_left`, `pad_right`, `repeat_str`, `reverse_string` |
| Wildcard matching | `std::text::glob` | `glob_match`, `glob_match_str` (`*`, `?`, `[a-z]`, `[!a-z]`) |
| Number & size formatting | `std::text::fmt` | `fmt_hex_u64`, `fmt_bin_u64`, `fmt_bytes_human`, `fmt_thousands_i64` |
| CLI arguments | `std::cli::args` | `cli_wants_help`, `cli_wants_version`, `cli_has_flag`, `cli_flag_value`, `cli_pos_count`, `cli_pos_arg` |
| Filesystem | `std::fs::fs` | `exists_s`, `read_to_string_s`, `write_string_s`, `copy_file`, `copy_file_s`, `mkdir_all`, `remove` |
| Buffered I/O & stderr | `std::io::buf`, `std::io::stdio` | `bufwriter_new`, `bufwriter_write_str`, `bufwriter_flush_stdout`, `bufwriter_flush_file`, `stdin_read_line`, `eprintln` |
| JSON DOM & query | `std::json::json` | `parse_string`, `query_path`, `pretty_print`, `stringify`, `as_string`, `as_i64`, `as_bool` |
| CSV (RFC 4180) | `std::text::csv` | `csv_row_count`, `csv_col_count`, `csv_field_at`, `csv_parse_i64` |
| Encoding & config | `std::encoding::{hex,base64,url,ini}` | `hex_encode`/`decode`, `base64_encode`/`decode`, `base64url_encode`, `url_encode`/`decode`, `query_get`, `ini_get`, `dotenv_get` |
| Crypto, checksums, UUID | `std::crypto::{sha256,crc32,fnv,uuid}` | `sha256_string`, `hmac_sha256_string`, `ct_eq_string`, `crc32_string`, `adler32_string`, `fnv1a_64`, `csprng_hex`, `uuid_v4`, `uuid_is_valid` |
| Compression | `std::compress::rle` | `rle_compress`, `rle_decompress` |
| Collections | `std::collections::{vec,hashmap,deque,heap,hashset,bitset}` | `I64Buf`, `ByteBuf`, `HashMapI64`, `DequeI64`, `MinHeapI64`, `HashSetI64`, `BitSet` |
| Sorting & stats | `std::algo::sort`, `std::math::stats` | `sort_i64`, `sort_i64_desc`, `binary_search_i64`, `dedup_sorted_i64`, `sum_i64`, `mean_f64`, `variance_f64`, `median_i64`, `percentile_i64` |
| UTC time & logging | `std::time::datetime`, `std::log::log` | `unix_now`, `unix_now_ms`, `format_iso8601_utc`, `format_duration_ms`, `log_info`, `log_warn`, `log_error`, `log_json` |
| Silicon + Kernel Seal | `std::security::seal` | `status`, `require`, `vault_new`, `vault_write_string`, `vault_read_string`, `vault_destroy`, `lockdown_compute_only`, `landlock_allow_dir`, `mseal_ro` |

---

## 4. Complete Zero-`unsafe` Blueprints

### Blueprint A: CLI Utility with `-h`/`--help` and Structured Logging

```python
import std::cli::args
import std::fs::fs
import std::log::log
import std::strings::string
import std::text::fmt

fn main() -> i32:
    if args::cli_wants_help() or args::cli_pos_count() < 1:
        println("usage: fileinfo <path>")
        if args::cli_wants_help():
            return 0
        return 2

    var path = args::cli_pos_arg(0)
    if not fs::exists_s(&path):
        log::log_error("input file does not exist")
        path.release()
        return 1

    var content = fs::read_to_string_s(&path)
    var human = fmt::fmt_bytes_human(content.len())
    var out = string::string_from("size = ")
    let _ = out.append(&human)
    out.println()

    out.release()
    human.release()
    content.release()
    path.release()
    return 0
```

### Blueprint B: JSON Path Query & Pretty-Printer

```python
import std::json::json
import std::strings::string

fn main() -> i32:
    var raw = string::string_from("{\"service\":\"wonkv\",\"ports\":[8080,8443]}")
    var doc = json::parse_string(&raw)
    var path = string::string_from("ports.1")
    let node = json::query_path(&doc, &path)
    println(f"https port = {json::as_i64(&doc, node).unwrap_or(0)}")

    var pretty = json::pretty_print(&doc)
    pretty.println()

    pretty.release()
    path.release()
    raw.release()
    return 0
```

### Blueprint C: RFC 4180 CSV Column Statistics Pipeline

```python
import std::collections::vec
import std::math::stats
import std::strings::string
import std::text::csv

fn main() -> i32:
    var data = string::string_from("name,latency_ms\napi,12\nworker,27\nproxy,9\n")
    let rows = csv::csv_row_count(&data)
    var vals = vec::i64buf_new()

    var r: i64 = 1
    while r < rows:
        var cell = csv::csv_field_at(&data, r, 1)
        let n = csv::csv_parse_i64(&cell).unwrap_or(0)
        let _ = vec::i64buf_push(&mut vals, n)
        cell.release()
        r = r + 1

    println(f"rows={rows - 1} sum={stats::sum_i64(&vals)} median={stats::median_i64(&vals).unwrap_or(0)}")
    vec::i64buf_free(&mut vals)
    data.release()
    return 0
```

### Blueprint D: Silicon + Kernel Sealed Secret Signer (`--seal-caps`)

```python
import std::crypto::sha256
import std::security::seal
import std::strings::string

fn main() -> i32:
    var vault = seal::vault_new(4096 as u64)
    let _ = seal::vault_write_str(&vault, 0 as u64, "top-secret-hmac-key")

    // Irreversibly block execve, socket, openat, ptrace, and W+X mmap
    let _ = seal::lockdown_compute_only()

    var key = seal::vault_read_string(&vault, 0 as u64, 19 as u64)
    var msg = string::string_from("authorize:tx:9981")
    var sig = sha256::hmac_sha256_string(&key, &msg)
    sig.println()

    sig.release()
    msg.release()
    key.release()
    seal::vault_destroy(&mut vault)
    return 0
```

Build with compiler-enforced capability sealing:

```bash
wonc build --seal-caps signer.won -o signer
./signer
```

## Native `won mcp` Server, `won.gbnf`, `llms.txt` & `won lib-verify` (`4.6.Z-nova`)

Connect Claude Desktop, Cursor, Zed, or any MCP-compatible agent directly to the compiled `won` binary over stdio:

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

### Built-in MCP Tools
- **`won_stdlib_lookup`**: Searches all 59 `std/` modules for real `pub fn` and `pub struct` declarations.
- **`won_check`**: Runs `wonc check --format=json` on submitted source or file paths and returns exact diagnostics.
- **`won_seal_audit`**: Runs `wonc audit --format=json` to report capabilities, `unsafe:` blocks, and `--seal-caps` requirements.
- **`won_test_snippet`**: Compiles and executes snippets natively with a 5-second `timeout` and automatic temp cleanup.

### Zero-Drift AI Specs & 4-Gate Library Verification
- **Formal Grammar**: `ai/won.gbnf` (for grammar-constrained decoding in local/open-weights agents).
- **Machine-Readable Docs**: [`llms.txt`](llms.txt) and [`llms-full.txt`](llms-full.txt) — verified in CI via `python3 tools/gen_ai_specs.py --check`.
- **4-Gate Verification**: `won lib-verify <module.won>` runs spec/compile/run, adversarial fuzzing, security/capability audit, and latency checks, outputting JSON.
