# Blueprint 2 — Binary COSE over Text JOSE (`-33%` Wire Savings)

**Problem:** Text-based **JOSE / JWT** tokens encode raw binary signatures in ASCII `base64url` (`4/3` expansion = **+33.3% wire tax**). For **ML-DSA-65**, that instantly inflates a `3,309`-byte raw signature into `4,412` characters before a single header or claim is added.

**Fix:** Wherever you control both endpoints — **passkeys (WebAuthn/FIDO2), mobile apps, IoT / embedded devices, and internal service-to-service RPCs** — adopt **IETF RFC 9964's binary COSE (`CBOR`)** format instead of text JOSE.

### Exact FIPS 204 & RFC 9964 Wire Comparison

Run our zero-dependency wire-budget calculator (optionally with your own claim payload size in bytes):

```bash
python3 ./blueprints/02_binary_cose_over_jose/wire_budget_calc.py
python3 ./blueprints/02_binary_cose_over_jose/wire_budget_calc.py --claims-bytes 384
```
