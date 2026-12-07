# Blueprint 3 — 16–32 KB Buffers, Multi-Packet TLS & PQC Gateways for Legacy Silicon

**Problems:**
1. **Default 8 KB HTTP header buffers** (nginx, Envoy, Node.js, CDNs, cloud ALBs) reject `Authorization: Bearer <ML-DSA JWT>` + tracing headers with **`HTTP 431 Request Header Fields Too Large`**.
2. **TLS 1.3 handshake growth:** Hybrid `ML-KEM-768` pushes the browser's `ClientHello` past a single `1,460`-byte TCP packet (broken legacy DPI firewalls drop fragmented handshakes), while a 3-cert `ML-DSA` X.509 chain (RFC 9881) swells to `15–20 KB`, exceeding the classic `14.6 KB` (`IW10`) initial TCP window.
3. **Legacy hardware:** Older HSMs, TPM 2.0 chips, smart cards, industrial controllers, and embedded IoT devices lack RAM and firmware update paths for kilobyte-sized lattice keys.

**Fixes:**
- Raise edge, ingress, and app HTTP header buffers cleanly to **16–32 KB** (see `nginx_pqc_headers.conf`).
- Test staging/production paths end-to-end with `test_header_buffer.sh` before enabling ML-DSA tokens.
- Verify middleboxes pass multi-packet `ClientHello` handshakes (`X25519MLKEM768`).
- Shield fixed-silicon HSMs, medical/industrial devices, and embedded IoT fleets behind a **modern PQC-terminating gateway** (OpenSSL 3.5+ / BoringSSL / AWS-LC) on an isolated segment until silicon refresh cycles catch up.

### Probe Your Proxy / WAF / Ingress Header Ceiling Safely

```bash
./blueprints/03_buffers_tls_and_legacy_silicon/test_header_buffer.sh https://staging.yourdomain.com
```
