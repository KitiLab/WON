# WON AI Guide (`ai/guide/`)

> **Status**: `IMPLEMENTED` (`v1.4`)
> **Current Guide**: [WON-AI-GUIDE-v1.4.md](WON-AI-GUIDE-v1.4.md)
> **Automated Verifier**: `ai/guide/verify_ai_guide.py`

This directory contains the canonical, versioned, **CI-verified** language guide for AI coding agents working with WON (`Edition 2026`).

Every fenced ```` ```won ```` code block in `WON-AI-GUIDE-v1.4.md` is automatically extracted, compiled with `wonc`, and executed by `ai/guide/verify_ai_guide.py` during CI (`tools/verify_all.sh`). No example in the guide can drift from the real compiler.

## Quick Verification

```bash
python3 ai/guide/verify_ai_guide.py --wonc dist/bin/wonc
```
