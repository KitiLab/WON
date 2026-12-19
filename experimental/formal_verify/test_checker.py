#!/usr/bin/env python3
"""Positive and adversarial negative tests for WON experimental proof checker."""

import copy
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from schema import SCHEMA_VERSION, obligation_hash
from checker import verify_certificate, ProofError


def make_cert(obligation, steps, conclusion_step):
    return {
        "schema_version": SCHEMA_VERSION,
        "obligation_sha256": obligation_hash(obligation),
        "obligation": obligation,
        "steps": steps,
        "conclusion_step": conclusion_step,
    }


def expect_reject(name, cert):
    try:
        verify_certificate(cert)
    except ProofError as e:
        print(f"  [PASS-REJECT] {name}: {e}")
        return
    raise AssertionError(f"SOUNDNESS BUG: invalid certificate '{name}' was ACCEPTED!")


def main():
    # 1. POSITIVE: Linear arithmetic contract (x >= 1, y >= 2 => x + y >= 3, i.e. -x - y <= -3)
    ob1 = {
        "name": "add_lower_bound",
        "premises": {
            "p1": {"kind": "ineq", "coeffs": {"x": -1}, "rhs": -1},
            "p2": {"kind": "ineq", "coeffs": {"y": -1}, "rhs": -2},
        },
        "goal": {"kind": "ineq", "coeffs": {"x": -1, "y": -1}, "rhs": -3},
    }
    cert1 = make_cert(
        ob1,
        [
            {"id": "s1", "rule": "assume", "premise": "p1"},
            {"id": "s2", "rule": "assume", "premise": "p2"},
            {
                "id": "s3",
                "rule": "linear_comb",
                "terms": [{"ref": "s1", "weight": 1}, {"ref": "s2", "weight": 1}],
                "fact": {"kind": "ineq", "coeffs": {"x": -1, "y": -1}, "rhs": -3},
            },
        ],
        "s3",
    )
    ok, msg = verify_certificate(cert1)
    assert ok
    print(f"  [PASS] Positive 1 (linear arithmetic): {msg}")

    # 2. POSITIVE: Bounds discharge + TIR->KATS load refinement
    # Premises: i >= 0 (-i <= 0), i + 1 <= n (i - n <= -1)
    ob2 = {
        "name": "checked_load_kats_refinement",
        "premises": {
            "nonneg": {"kind": "ineq", "coeffs": {"i": -1}, "rhs": 0},
            "inbounds": {"kind": "ineq", "coeffs": {"i": 1, "n": -1}, "rhs": -1},
        },
        "goal": {
            "kind": "kats_refines",
            "tir_op": "tir.load_checked_i64",
            "kats_op": "kats.mov_r64_mem",
            "operands": ["r0", "r1", "i"],
        },
    }
    cert2 = make_cert(
        ob2,
        [
            {"id": "a1", "rule": "assume", "premise": "nonneg"},
            {"id": "a2", "rule": "assume", "premise": "inbounds"},
            {"id": "b1", "rule": "bounds_discharge", "index_var": "i", "len_var": "n", "lo_ref": "a1", "hi_ref": "a2"},
            {
                "id": "r1",
                "rule": "kats_refine",
                "tir_op": "tir.load_checked_i64",
                "kats_op": "kats.mov_r64_mem",
                "operands": ["r0", "r1", "i"],
                "bounds_ref": "b1",
            },
        ],
        "r1",
    )
    ok, msg = verify_certificate(cert2)
    assert ok
    print(f"  [PASS] Positive 2 (bounds + TIR->KATS refinement): {msg}")

    # 3. NEGATIVE: Negative Farkas weight (attempts to flip inequality direction)
    bad1 = copy.deepcopy(cert1)
    bad1["steps"][2]["terms"][0]["weight"] = -1
    expect_reject("negative_farkas_weight", bad1)

    # 4. NEGATIVE: Unsound strengthening (-x - y <= -4 from -x - y <= -3)
    bad2 = copy.deepcopy(cert1)
    bad2["obligation"]["goal"]["rhs"] = -4
    bad2["obligation_sha256"] = obligation_hash(bad2["obligation"])
    bad2["steps"][2]["fact"]["rhs"] = -4
    expect_reject("unsound_strengthening", bad2)

    # 5. NEGATIVE: Tampered obligation hash
    bad3 = copy.deepcopy(cert1)
    bad3["obligation_sha256"] = "0" * 64
    expect_reject("tampered_obligation_hash", bad3)

    # 6. NEGATIVE: Forged bounds (off-by-one: i <= n instead of i < n)
    bad4 = copy.deepcopy(cert2)
    bad4["obligation"]["premises"]["inbounds"]["rhs"] = 0
    bad4["obligation_sha256"] = obligation_hash(bad4["obligation"])
    expect_reject("off_by_one_bounds_forgery", bad4)

    # 7. NEGATIVE: Checked load refinement without bounds_ref
    bad5 = copy.deepcopy(cert2)
    del bad5["steps"][3]["bounds_ref"]
    expect_reject("unchecked_kats_load_refinement", bad5)

    # 8. NEGATIVE: Unverified TIR->KATS opcode pair
    bad6 = copy.deepcopy(cert2)
    bad6["obligation"]["goal"]["kats_op"] = "kats.syscall_raw"
    bad6["obligation_sha256"] = obligation_hash(bad6["obligation"])
    bad6["steps"][3]["kats_op"] = "kats.syscall_raw"
    expect_reject("unverified_kats_opcode", bad6)

    print("\n[ALL PASS] Experimental formal_verify checker: 2 positive + 6 adversarial negative tests passed!")


if __name__ == "__main__":
    main()
