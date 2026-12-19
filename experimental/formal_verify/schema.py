"""Canonical schema for won.proof/v1 obligations and proof certificates (strict JSON)."""

from typing import Dict, Any, Tuple
import hashlib
import json


SCHEMA_VERSION = "won.proof/v1"


def _reject_dup_keys(pairs):
    obj = {}
    for k, v in pairs:
        if k in obj:
            raise ValueError(f"Duplicate JSON key rejected: {k!r}")
        obj[k] = v
    return obj


def _reject_bad_const(val):
    raise ValueError(f"Non-standard JSON constant rejected: {val!r}")


def parse_strict_json(raw: str) -> Any:
    """Parse JSON rejecting duplicate keys and NaN/Infinity/-Infinity (FV-05)."""
    return json.loads(raw, object_pairs_hook=_reject_dup_keys, parse_constant=_reject_bad_const)


def normalize_ineq(coeffs: Dict[str, int], rhs: int) -> Tuple[Tuple[Tuple[str, int], ...], int]:
    """Canonical representation of sum(c * var) <= rhs with zero coefficients stripped."""
    if not isinstance(coeffs, dict) or not isinstance(rhs, int) or isinstance(rhs, bool):
        raise ValueError("Invalid inequality: coeffs must be dict[str, int] and rhs must be int")
    items = []
    for k, v in coeffs.items():
        if not isinstance(k, str) or not k:
            raise ValueError("Variable name must be non-empty str")
        if not isinstance(v, int) or isinstance(v, bool):
            raise ValueError(f"Coefficient for {k} must be int")
        if v != 0:
            items.append((k, v))
    items.sort()
    return (tuple(items), rhs)


def obligation_hash(obligation: Dict[str, Any]) -> str:
    """Deterministic SHA-256 hash of a verification obligation (allow_nan=False)."""
    canonical = json.dumps(
        obligation, sort_keys=True, separators=(",", ":"), allow_nan=False
    ).encode("utf-8")
    return hashlib.sha256(canonical).hexdigest()
