# Security Policy for WON

The WON team takes language runtime safety, compiler integrity, and supply chain security seriously.

---

## Supported Versions

| Version | Status | Security Support |
| :--- | :--- | :--- |
| `4.0.2+` (AETHER Turbo) | Active / Audit-Hardened | Active security support (63/63 audit findings remediated) |
| `<= 4.0.1` | Superseded | Upgrade to `4.0.2+` |

## Reporting a Vulnerability

If you identify a security issue, memory corruption vulnerability, or compiler code-execution flaw:

1. **Do not disclose publicly** in an open GitHub issue or public forum.
2. Email the maintainers directly at `security@kitilab.com` with:
   - Description of the vulnerability.
   - Minimal reproduction code (`.won` source or compiler command line).
   - Expected vs actual behavior.
   - Affected platforms or architectures.
3. You will receive an initial response within 48 hours.
4. Once verified, a fix will be prepared in private and published with an appropriate advisory.
