# Pattern 3 — PQC-Terminating Gateway for Legacy Silicon & Buffer Hygiene

## Context
Two physical and network boundaries break silently during post-quantum rollouts:
1. **8 KB HTTP header ceilings & TLS middleboxes:** Default reverse-proxy buffers (`nginx`, `Envoy`, `Node.js`, CDNs, cloud load balancers) throw **`HTTP 431`** once `ML-DSA` tokens join tracing headers; legacy DPI firewalls drop hybrid `ML-KEM-768` TLS 1.3 `ClientHello` packets that span more than one `1,460`-byte TCP segment.
2. **Fixed-silicon legacy hardware:** Older HSMs, TPM 2.0 chips, smart cards, industrial PLCs, medical devices, and embedded IoT bootloaders have fixed RSA/ECC silicon, `64–256 KB` RAM, and frozen firmware that cannot store or compute kilobyte-sized lattice keys.

## Architecture

```text
Public Internet (Hybrid X25519MLKEM768 + P-384 / ML-DSA)
                       |
                       v
        +------------------------------------+
        |  PQC-Terminating Edge Gateway      |
        |  • OpenSSL 3.5+ / BoringSSL / AWS-LC|
        |  • 16-32 KB HTTP header buffers    |
        |  • Multi-packet ClientHello tested |
        +-----------------+------------------+
                          |  (Isolated private VLAN / mTLS / IPsec)
                          v
        +------------------------------------+
        |  Legacy Hardware / Fixed Silicon   |
        |  • Older HSMs & TPM 2.0 modules    |
        |  • Embedded IoT & OT controllers   |
        |  • Scheduled for hardware refresh  |
        +------------------------------------+
```

## Operational Checklist
1. **Raise buffers end-to-end:** Audit CDN → WAF → ALB/NLB → Kubernetes Ingress → reverse proxy → app server so every hop permits **16–32 KB** request headers (see [`../blueprints/03_buffers_tls_and_legacy_silicon/nginx_pqc_headers.conf`](../blueprints/03_buffers_tls_and_legacy_silicon/nginx_pqc_headers.conf)).
2. **Test before rollout:** Run [`../blueprints/03_buffers_tls_and_legacy_silicon/test_header_buffer.sh`](../blueprints/03_buffers_tls_and_legacy_silicon/test_header_buffer.sh) against staging endpoints.
3. **Isolate legacy silicon:** Never expose unpatchable RSA/P-256 hardware directly to untrusted networks; terminate hybrid PQC at the gateway and track hardware replacement dates in your asset register.
