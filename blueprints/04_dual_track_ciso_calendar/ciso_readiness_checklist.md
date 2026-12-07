# Dual-Track PQC & P-256 Readiness Checklist (2026–2027)

Use this checklist alongside `scripts/pqc_inventory_audit.sh` to turn the compressed 2026–2027 cryptographic calendar into calm, verifiable engineering sprints.

---

## Track A — Confidentiality (Execute Now)
*Goal: Shut down harvest-now, decrypt-later exposure on live traffic.*

- [ ] Enable hybrid `X25519MLKEM768` TLS 1.3 key exchange at CDN / edge / load balancer (`BoringSSL`, `AWS-LC`, `OpenSSL 3.5+`).
- [ ] Upgrade bastion hosts and developer workstations to **OpenSSH 10.0+** (`mlkem768x25519-sha256` default KEX).
- [ ] Verify corporate firewalls and DPI middleboxes cleanly pass multi-packet (`> 1,460 B`) hybrid TLS `ClientHello` handshakes.
- [ ] Upgrade Go services to **Go 1.24+** (`crypto/mlkem` + hybrid TLS 1.3 enabled by default).

---

## Track B — Identity, Certificates & Signatures (Staged Ahead of Mar 15, 2027)
*Goal: Eliminate P-256 CA distrust risk and remove wire/hardware blockers before rolling out ML-DSA.*

### Phase 1: Complete Discovery (Week 1)
- [ ] Scan all public HTTPS endpoints with `./scripts/check_tls_chain.sh --file domains.txt` for `ASN1 OID: prime256v1` on **Depth 1+** Intermediate CAs.
- [ ] Run `./scripts/pqc_inventory_audit.sh --aws` (ACM `EC_prime256v1` & KMS `ECC_NIST_P256`).
- [ ] Run `./scripts/pqc_inventory_audit.sh --gcp --project <id>` (Cloud KMS `EC_SIGN_P256` & Certificate Manager).
- [ ] Run `./scripts/pqc_inventory_audit.sh --azure --vault <name>` (Key Vault P-256 keys & certificates).
- [ ] Inventory non-cloud signing surfaces: JWT issuers, container image signers, CI/CD artifact signing, HSMs, TPM 2.0, smart cards, embedded IoT bootloaders.

### Phase 2: Eliminate March 15, 2027 P-256 CA Exposure (Q1 2027 Hard Stop)
- [ ] Rotate all public-facing Intermediate CA chains from P-256 (`prime256v1`) to **P-384** (or higher) well ahead of **March 15, 2027**.
- [ ] Confirm automated ACME / cert-manager renewal profiles explicitly request P-384+ issuing chains.

### Phase 3: Remove Wire & Silicon Bottlenecks Before Enabling ML-DSA (RFC 9964 / RFC 9881)
- [ ] **Blueprint 1:** Move browser-facing JWT cookies behind a BFF using 32-byte opaque session IDs (`check_cookie_budget.sh`).
- [ ] **Blueprint 2:** Adopt binary **COSE** (`CBOR`) on passkeys, mobile, IoT, and internal RPCs to drop the 33% base64url tax (`wire_budget_calc.py`).
- [ ] **Blueprint 3:** Raise CDN/WAF/ALB/Ingress/nginx HTTP header buffers to **16–32 KB** (`test_header_buffer.sh`, `nginx_pqc_headers.conf`).
- [ ] **Blueprint 3:** Place modern PQC-terminating gateways in front of fixed-silicon HSMs and embedded IoT fleets until hardware refresh cycles complete.
- [ ] Stage **ML-DSA-65** (`FIPS 204` / `RFC 9964` `AKP` 32-byte seeds) in shadow/canary traffic with latency & `HTTP 431` telemetry before broad cutover.
