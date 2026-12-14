# WON Plain-Text C11 Bootstrap Seed (`bootstrap/seed/`)

> **Status**: `IMPLEMENTED` (ADR-010 Criterion 10 — Go Retired)

`wonc.won.c` is the verified, plain-text, zero-binary Stage-2 C11 source emitted by the self-hosted WON compiler (`compiler/wonc/main.won`). It enables **100% Go-free cold bootstrap** on any POSIX system with only a standard C11 compiler (`clang` or `gcc`).

## Cold Bootstrap Procedure (Linux & macOS)

```bash
# Linux
cc -std=c11 -O2 -Istd/runtime bootstrap/seed/wonc.won.c -o /tmp/wonc_seed -pthread -ldl

# macOS
clang -std=c11 -O2 -Istd/runtime bootstrap/seed/wonc.won.c -o /tmp/wonc_seed -pthread

# Rebuild Stage 2 & Stage 3 strictly from WON sources and verify bit-identical convergence
/tmp/wonc_seed build -o /tmp/wonc2 compiler/wonc/main.won
/tmp/wonc2 build -o /tmp/wonc3 compiler/wonc/main.won
cmp -s /tmp/wonc2.won.c /tmp/wonc3.won.c && echo "STAGE 2 == STAGE 3 CONVERGED"
```

## Policy (ADR-010)
- **Zero checked-in binaries**: Only auditable plain-text C11 source is stored here.
- **Reproducible**: Every update to `bootstrap/seed/wonc.won.c` must match `Stage 2 == Stage 3` bit-for-bit (`cmp -s`).
