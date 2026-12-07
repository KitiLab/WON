# Source-Based C11 Disaster Recovery Archive (ADR-010 Criterion 8)

Date: 2026-12-07

## Policy

1. No precompiled host binaries are committed into Git history.
2. Recovery does NOT require Go or `wonc0`.
3. Recovery uses the converged ISO C11 emission (`wonc2.won.c`) together with the header-only runtime shim `std/runtime/won_rt.h`.

## Reproducible Source-Based Recovery Procedure

Given a converged C11 source snapshot (`/tmp/wonc2.won.c` produced by Stage 2, SHA-256 `870f5d072df371ad41a296823f689c37d13ee533fef2b58696b4964bd66035b3`):

```bash
# On macOS (x86_64 or ARM64) or Linux (x86_64 glibc):
cc -std=c11 -O2 -Istd/runtime /tmp/wonc2.won.c -o /tmp/wonc_recovered
/tmp/wonc_recovered version
/tmp/wonc_recovered build -o /tmp/wonc_rebuilt compiler/wonc/main.won
cmp -s /tmp/wonc2.won.c /tmp/wonc_rebuilt.won.c
```

## Verification Output (`macos-x86_64`, Apple Clang 21.0.0)

```text
$ clang -std=c11 -O2 -Istd/runtime /tmp/wonc2.won.c -o /tmp/wonc_recovered
$ /tmp/wonc_recovered version
wonc version 0.3.0-selfhosted (WON Stage 1/2)
macos-x86_64
Mach-O
$ /tmp/wonc_recovered check compiler/wonc/main.won
wonc check: OK
```
