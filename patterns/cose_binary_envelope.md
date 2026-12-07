# Pattern 2 — Binary COSE Envelope & Compact RFC 9964 `AKP` Keys

## Context
Text-based **JOSE / JWT** uses `base64url` encoding (`4/3` expansion = **+33.3%** wire overhead). On kilobyte-scale lattice signatures, that overhead costs **over 1.1 KB per signature** for `ML-DSA-65` and **over 1.5 KB** for `ML-DSA-87`.

## RFC 9964 Key Representation (`AKP`)
IETF **RFC 9964** (May 2026) introduces the **`AKP` (Algorithm Key Pair)** key type for both JOSE (`JWK`) and COSE (`COSE_Key`), allowing private keys to be stored as a compact **32-byte seed** rather than kilobytes of expanded polynomials:

```json
{
  "kty":  "AKP",
  "alg":  "ML-DSA-65",
  "pub":  "<1,952 raw bytes base64url-encoded>",
  "priv": "<32-byte compact seed base64url-encoded>"
}
```

## When to Choose COSE over JOSE

| Surface | Recommended Wire Format | Why |
| :--- | :--- | :--- |
| **Passkeys / WebAuthn / FIDO2** | **COSE (`CBOR`)** | Native binary framing; avoids base64url inflation on BLE/NFC/USB transports |
| **Mobile Apps & Native Clients** | **COSE (`CBOR`)** | Cuts `ML-DSA-65` signature from `4,412 B` back to `3,309 B` |
| **IoT / Embedded / Constrained Links** | **COSE (`CBOR`)** | Critical for small MTU and flash/RAM budgets |
| **Internal gRPC / Service Mesh** | **COSE (`CBOR`)** or raw protobuf bytes | Eliminates ASCII tax across every internal hop |
| **Public OIDC / Federated Browser APIs** | **JOSE (`JWT`)** behind a **BFF** | Standard interoperability while Pattern 1 shields browser cookies |

## Calculate Your Exact Wire Savings
Run [`../blueprints/02_binary_cose_over_jose/wire_budget_calc.py`](../blueprints/02_binary_cose_over_jose/wire_budget_calc.py) with your own `--claims-bytes` payload size.
