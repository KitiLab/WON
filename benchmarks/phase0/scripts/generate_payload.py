#!/usr/bin/env python3
"""
Generate deterministic 1MB test payload for Phase 0B benchmarks
Record exact SHA-256 fingerprint to ensure identical workload across all languages.
"""

import hashlib
import os

PAYLOAD_SIZE = 1048576  # 1 MB (1024 * 1024)
OUTPUT_PATH = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "..", "payloads", "payload_1mb.txt")
)

PATTERN = (
    "WON: An independent, high-performance compiled programming language.\n"
    "One tool. One file. Any C library. Built for AI agents.\n"
    "Designed and engineered by KitiLab. Performance without compromises.\n"
    "Memory-safety with ownership-lite semantics, zero GC pauses, no GIL.\n"
)

def generate_payload():
    os.makedirs(os.path.dirname(OUTPUT_PATH), exist_ok=True)
    pattern_bytes = PATTERN.encode("utf-8")
    period = len(pattern_bytes)
    
    repeats = (PAYLOAD_SIZE // period) + 1
    full_data = (pattern_bytes * repeats)[:PAYLOAD_SIZE]

    with open(OUTPUT_PATH, "wb") as f:
        f.write(full_data)

    sha256_hash = hashlib.sha256(full_data).hexdigest()
    print(f"Generated 1MB deterministic benchmark payload: {OUTPUT_PATH}")
    print(f"Payload length: {len(full_data)} bytes")
    print(f"SHA-256: {sha256_hash}")
    return sha256_hash

if __name__ == "__main__":
    generate_payload()
