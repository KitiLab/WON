<!-- Auto-synced from std/README.md by tools/sync_docs_site.py -->

# WON v4.6.0 Standard Library (`std/`)

- **Status**: `IMPLEMENTED` (`v4.6.0-selfhosted`, Edition `2026`, Go-Free Self-Hosted)

## Modules

- `std/core/`: `memory.won` (low-level allocation/memory helpers), `math.won` (integer min/max/clamp/abs/gcd/pow/popcount)
- `std/gpu/`: `gpu.won` (CUDA-free portable GPU compute: Apple Metal MSL & Vulkan/WebGPU WGSL shader emission + `vec_add_f32`, `saxpy_f32`, `relu_f32`, tiled `matmul_f32`)
- `std/math/`: `tensor.won` (IEEE-754 `bf16`/`f16` conversions `f32_to_bf16`/`bf16_to_f32`/`f32_to_f16`/`f16_to_f32`, `dot_f64`, `cosine_sim_f64`, `dot_f32`, `axpy_f64`, `matmul_f64` (AVX2/NEON SIMD)`)
- `std/mem/`: `arena.won` (O(1) nanosecond bump arena allocator `Arena`, `arena_alloc`, `arena_reset`)
- `std/crypto/`: `sha256.won` (pure-WON FIPS 180-4 SHA-256 `sha256_raw`/`sha256_hex`/`sha256_str`/`sha256_string`, RFC 2104/4231 `hmac_sha256_*`, and constant-time `ct_eq_string`)
- `std/io/`: `files.won` (file read/write/exists/mkdir_p), `stdio.won` (stdout/stdin helpers)
- `std/fs/`: `fs.won` (file, directory, and secure temp-path helpers)
- `std/collections/`: `vec.won` (`ByteBuf`, `I64Buf` with checked overflow guards), `hashmap.won` (`HashMapI64`)
- `std/sync/`: `sync.won` (Zero-GIL `pthread` `Scope`, `AtomicI64`, `Mutex[T]`, bounded `ChanI64`), `spsc.won` (lock-free cache-line-aligned C11 atomic `SpscI64` ring buffer)
- `std/net/`: `tcp.won` (loopback POSIX TCP listener & client), `poller.won` (portable non-blocking POSIX `poll(2)` event-loop multiplexer & pipe helpers)
- `std/python/`: `cpython.won` (GIL-safe zero-IPC embedded CPython C-API & `PyMemoryView`), `arrow.won` (Apache Arrow C Data Interface zero-copy exchange), `dlpack.won` (DLPack v1.0 zero-copy `DLManagedTensor` export for `i64`/`bf16`)
- `std/path/`: `path.won` (path join/basename/extension helpers)
- `std/env/`: `env.won` (`get`, `cwd`, `env_argc`, `env_arg_ptr`)
- `std/time/`: `time.won` (`monotonic_ns`, `sleep_ms`)
- `std/process/`: `process.won` (`run_exec` via `posix_spawnp`)
- `std/strings/`: `string.won` (owned `String` builder/trim/parse), `utf8.won` (UTF-8 validation, byte comparison, FNV-1a 64-bit hash)
- `std/text/`: `csv.won` (pure-WON zero-`unsafe` RFC 4180 CSV parser `csv_row_count`, `csv_col_count`, `csv_field_at`, `csv_parse_i64`)
- `std/json/`: `json.won` (JSON token & escape helpers)
- `std/security/`: `sandbox.won` (OS process hardening), `seal.won` (WON Silicon + Kernel Seal: `SecretVault`, `mseal_ro`, `lockdown_*`, `landlock_allow_*`, `status`/`require`)
- `std/test/`: `assert.won` (test assertion helpers)
- `std/runtime/`: `won_rt.h` (portable C11/POSIX runtime header with Arena, SPSC atomics, `bf16`/`f16`, dot/cosine, and `poll(2)`), `won_py_rt.h` (`pthread_once` + GIL-guarded CPython embedding header), `won_dlpack_rt.h` (DLPack v1.0 C ABI), `won_arrow_rt.h`, `won_sqlite_rt.h`, `won_curl_rt.h`

### Binary Endianness Readers (`std::core::bytes`)

Bounds-checked little-endian and big-endian readers (`read_u8`, `read_u16_le`, `read_u32_le`, `read_u64_le`, `read_u16_be`, `read_u32_be`, `read_u64_be`) in `std/core/bytes.won` for zero-copy binary header parsing, network protocols, and systems runtimes.
