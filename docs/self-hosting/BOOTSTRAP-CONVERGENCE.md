# ADR-010 Bootstrap Convergence Evidence

Date: 2026-12-07
Host: `macos-x86_64` (macOS 26.7.3, Apple Clang 21.0.0, Go 1.27.4)

## Pipeline Summary

| Stage | Compiler | Target Input | Command | Output Binary |
| :--- | :--- | :--- | :--- | :--- |
| Stage 0 -> 1 | `wonc0` (`compiler/poc/cmd/wonc`) | `compiler/wonc/main.won` | `cd compiler/poc && go run ./cmd/wonc build --no-cache -o /tmp/wonc1 ../../compiler/wonc/main.won` | `/tmp/wonc1` |
| Stage 1 -> 2 | `wonc1` | `compiler/wonc/main.won` | `/tmp/wonc1 build -o /tmp/wonc2 compiler/wonc/main.won` | `/tmp/wonc2` |
| Stage 2 -> 3 | `wonc2` | `compiler/wonc/main.won` | `/tmp/wonc2 build -o /tmp/wonc3 compiler/wonc/main.won` | `/tmp/wonc3` |

## Zero-Go Linkage Verification

```text
$ otool -L /tmp/wonc2
/tmp/wonc2:
	/usr/lib/libSystem.B.dylib (compatibility version 1.0.0, current version 1356.0.0)
```

`wonc2` links exclusively against `/usr/lib/libSystem.B.dylib` with zero Go runtime dependency.

## Bit-for-Bit C11 Convergence (`Emit(wonc1) == Emit(wonc2)`)

Both `/tmp/wonc2.won.c` (emitted by `wonc1`) and `/tmp/wonc3.won.c` (emitted by `wonc2`) are identical byte-for-byte:

- Lines: `4205`
- Bytes: `211858`
- `cmp -s /tmp/wonc2.won.c /tmp/wonc3.won.c`: exit code `0` (`CONVERGED_EXACT`)
- SHA-256 (`/tmp/wonc2.won.c`): `e2089ec7cbcfcd6c03951a480d35e3f1876a9d59e54d223388bdcfa593b913c7`
- SHA-256 (`/tmp/wonc3.won.c`): `e2089ec7cbcfcd6c03951a480d35e3f1876a9d59e54d223388bdcfa593b913c7`

## Functional Smoke Check

```text
$ /tmp/wonc3 version
wonc version 0.3.0-selfhosted (WON Stage 1/2)
macos-x86_64
Mach-O
$ /tmp/wonc3 check compiler/wonc/main.won
wonc check: OK
$ /tmp/wonc3 build -o /tmp/smoke_test /tmp/smoke_test.won && /tmp/smoke_test
EXIT=42
```
