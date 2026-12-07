# Pattern 4 — Crypto-Agile Key Rotation & Dual-Track Rollout

## Context
Post-quantum migration spans two distinct risk timelines that should not block each other:
- **Confidentiality risk is retroactive:** Encrypted traffic captured today can be stored and decrypted later (*harvest-now, decrypt-later*).
- **Authentication / signature risk is time-bound and deadline-driven:** Including Chrome's **March 15, 2027** distrust of **P-256** Certificate Authority keys (`prime256v1`).

## The Dual-Track Pattern

```text
TRACK A (Confidentiality — Immediate)
  Enable hybrid ML-KEM-768 (X25519MLKEM768) in TLS 1.3 & OpenSSH 10.0+ NOW.
  -> Zero certificate-chain churn; stops harvest-now, decrypt-later immediately.

TRACK B (Identity & Signatures — Staged with Telemetry)
  Step 1: Discover all P-256 TLS chains (Depth 1+ CAs) & cloud KMS signing keys.
  Step 2: Rotate public P-256 Intermediate CAs to P-384+ before March 15, 2027.
  Step 3: Upgrade core libraries (OpenSSL 3.5+, OpenSSH 10.0+, Go 1.24+, AWS-LC).
  Step 4: Stage RFC 9964 ML-DSA-65 via algorithm-agile verifiers (JWKS/AKP)
          in canary traffic while monitoring HTTP 431, handshake RTT, and CPU.
```

## Crypto-Agility Rules for Verifiers
- **Never hardcode a single signing algorithm or key length** in JWT/COSE verifiers or database schemas (avoid `VARCHAR(256)` columns for signatures or public keys!).
- **Key by `kid` + explicit `alg` allowlist** (`ES384`, `EdDSA`, `ML-DSA-65`) so classical and post-quantum keys coexist cleanly during multi-month rotations.
- **Keep private key storage compact:** Store RFC 9964 **32-byte seeds** (`AKP` `priv`) in KMS/secret vaults and expand deterministically in memory.

## Companion Tools
- [`../scripts/pqc_inventory_audit.sh`](../scripts/pqc_inventory_audit.sh) — Multi-cloud discovery
- [`../blueprints/04_dual_track_ciso_calendar/check_local_libraries.sh`](../blueprints/04_dual_track_ciso_calendar/check_local_libraries.sh) — Host library check
- [`../blueprints/04_dual_track_ciso_calendar/ciso_readiness_checklist.md`](../blueprints/04_dual_track_ciso_calendar/ciso_readiness_checklist.md) — Sprint checklist
