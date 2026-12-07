# Blueprint 4 — Dual-Track CISO Migration Calendar (2026–2027)

Under the compressed 2026–2027 cryptographic calendar (including Chrome's **March 15, 2027** distrust of P-256 Certificate Authority keys), separating **confidentiality** from **authentication/signing** turns an overwhelming headline into two calm, disciplined engineering tracks:

- **Track A (Confidentiality — Do Right Now):** Enable hybrid **ML-KEM-768** (`X25519MLKEM768`) on TLS 1.3 and SSH (`OpenSSH 10.0+`) immediately to shut down *harvest-now, decrypt-later* exposure.
- **Track B (Identity & Signatures — Staged with Telemetry):**
  1. Audit all public TLS chains (`prime256v1`) and cloud signing keys (AWS ACM/KMS, GCP KMS, Azure Key Vault).
  2. Rotate P-256 Intermediate/Root CA chains to **P-384+** well before **March 15, 2027**.
  3. Upgrade local/server crypto libraries (`OpenSSL 3.5+`, `OpenSSH 10.0+`, `Go 1.24+`, `BoringSSL`/`AWS-LC`).
  4. Apply Blueprints 1–3 (BFF cookies, binary COSE, 16–32 KB proxy buffers, PQC gateways for legacy silicon) and roll out **ML-DSA** calmly with telemetry.

### Check Local Shipping Libraries

```bash
./blueprints/04_dual_track_ciso_calendar/check_local_libraries.sh
```

See also [`ciso_readiness_checklist.md`](ciso_readiness_checklist.md) for a copy-paste sprint checklist.
