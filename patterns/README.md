# Post-Quantum Production Patterns

Reusable architectural patterns for deploying **NIST FIPS 203 (`ML-KEM`)**, **FIPS 204 (`ML-DSA`)**, and **IETF RFC 9964** without tripping browser, proxy, TLS, or legacy-silicon walls.

| Pattern | Solves | Guide |
| :--- | :--- | :--- |
| **1. BFF Opaque Session Gateway** | RFC 6265 `4,096 B` browser cookie ceiling & silent login loops | [`bff_session_gateway.md`](bff_session_gateway.md) |
| **2. Binary COSE Envelope (RFC 9964)** | `+33%` base64url ASCII tax (`4,412 B` → `3,309 B`) & compact `32 B` `AKP` seeds | [`cose_binary_envelope.md`](cose_binary_envelope.md) |
| **3. PQC-Terminating Gateway** | Legacy fixed-silicon HSMs, TPM 2.0, IoT, `HTTP 431` buffers & TLS DPI drops | [`pqc_terminating_gateway.md`](pqc_terminating_gateway.md) |
| **4. Crypto-Agile Dual-Track Rollout** | Separating immediate `ML-KEM` confidentiality from staged `P-384` / `ML-DSA` signing | [`crypto_agility_dual_track.md`](crypto_agility_dual_track.md) |

Pair these architecture patterns with the runnable read-only audit scripts in [`../scripts/`](../scripts/) and the hands-on verification tools in [`../blueprints/`](../blueprints/).
