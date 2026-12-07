#!/usr/bin/env python3
"""Aquana Press — ML-DSA-Audit (Blueprint 2: Binary COSE vs Text JOSE).

Zero-dependency calculator comparing classical Ed25519 against NIST FIPS 204
(ML-DSA-44, ML-DSA-65, ML-DSA-87) under RFC 9964 binary COSE vs base64url JOSE
(JWT) encoding, checked against RFC 6265 (4,096 B cookie) and default 8,192 B
reverse-proxy HTTP header ceilings.
"""

from __future__ import annotations

import argparse
import math

COOKIE_CAP = 4096
PROXY_CAP = 8192

# (name, raw_sig_bytes, pub_key_bytes, rfc9964_seed_priv_bytes)
ALGORITHMS = [
    ("Ed25519",   64,   32,   32),
    ("ML-DSA-44", 2420, 1312, 32),
    ("ML-DSA-65", 3309, 1952, 32),
    ("ML-DSA-87", 4627, 2592, 32),
]


def b64url_len(raw_bytes: int) -> int:
    """Base64url unpadded character count: ceil(4 * n / 3)."""
    return math.ceil(raw_bytes * 4 / 3)


def main() -> None:
    parser = argparse.ArgumentParser(description="Compare RFC 9964 COSE vs JOSE wire budgets.")
    parser.add_argument(
        "--claims-bytes",
        type=int,
        default=256,
        help="Raw JSON/CBOR claims payload size in bytes (default: 256).",
    )
    parser.add_argument(
        "--extra-headers-bytes",
        type=int,
        default=2048,
        help="Typical auxiliary HTTP headers (traceparent, cookies, user-agent; default: 2048).",
    )
    args = parser.parse_args()

    jose_hdr_b64 = b64url_len(48)
    claims_b64 = b64url_len(args.claims_bytes)
    cose_overhead = 28  # CBOR Sign1 array + protected header map

    print(
        f"RFC 9964 Wire Budget Calculator "
        f"(claims={args.claims_bytes} B, aux_http_headers={args.extra_headers_bytes} B)"
    )
    print("-" * 102)
    print(
        f"{'Algorithm':<11} | {'Raw Sig':>8} | {'b64url Sig':>10} | "
        f"{'COSE Token':>10} | {'JOSE JWT':>9} | {'Saved by COSE':>13} | {'Wall Status'}"
    )
    print("-" * 102)

    for name, raw_sig, _pub, _seed in ALGORITHMS:
        sig_b64 = b64url_len(raw_sig)
        cose_total = raw_sig + args.claims_bytes + cose_overhead
        jose_total = jose_hdr_b64 + 1 + claims_b64 + 1 + sig_b64
        saved = jose_total - cose_total
        pct = (saved / jose_total) * 100.0

        walls = []
        if jose_total > COOKIE_CAP:
            walls.append("BREAKS 4KB COOKIE")
        if (jose_total + args.extra_headers_bytes) > PROXY_CAP:
            walls.append("RISKS 8KB HTTP 431")
        status = ", ".join(walls) if walls else "Fits 4KB & 8KB"

        print(
            f"{name:<11} | {raw_sig:>6,} B | {sig_b64:>8,} B | "
            f"{cose_total:>8,} B | {jose_total:>7,} B | "
            f"{saved:>5,} B ({pct:4.1f}%) | {status}"
        )
    print("-" * 102)
    print("Note: RFC 9964 AKP private keys store a 32-byte compact seed for all ML-DSA levels.")


if __name__ == "__main__":
    main()
