# Official libcurl Binding (`bindings/libcurl`)

> **Status**: `IMPLEMENTED` (`v1.3`)  
> **Runtime Header**: `std/runtime/won_curl_rt.h`  
> **Safe Wrapper**: `bindings/libcurl/curl.won`  
> **Contract**: `bindings/libcurl/generated/libcurl_binding.json`

## Modes

- **Default (`dlopen`)**: Loads host `libcurl.so.4` / `libcurl.so` (Linux) or `libcurl.dylib` (macOS) in-process with zero extra linker flags (supports HTTP and HTTPS via the host TLS backend).
- **Direct (`-DWON_CURL_DIRECT -lcurl`)**: Includes `<curl/curl.h>` and links `libcurl` directly.

## Ownership & Thread-Safety Contracts

- `CurlClient` (`CURL *`): `opaque_handle` released automatically via `impl Drop` (`won_curl_easy_cleanup`). Per libcurl rules, handles are `unsync` (use one handle per thread).
- `CURLOPT_WRITEFUNCTION`: `sync_scoped` C callback that streams response bytes into a heap buffer during `curl_easy_perform`.
- `curl_easy_setopt`: `variadic: true` with explicit `requires_unsafe: true`.
