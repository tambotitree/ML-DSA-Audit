# Four Calm Engineering Blueprints

Hands-on verification scripts, configuration snippets, and migration checklists corresponding one-to-one with the **Four Calm Engineering Blueprints** presented in **Series 010, Episode 4 (*The 4.5 KB Wire Catch*)**:

1. [**`01_bff_opaque_cookies/`**](01_bff_opaque_cookies/) — Measure live `Set-Cookie` headers against RFC 6265's `4,096 B` ceiling and isolate `ML-DSA` JWTs behind a BFF.
2. [**`02_binary_cose_over_jose/`**](02_binary_cose_over_jose/) — Calculate exact FIPS 204 & RFC 9964 byte savings when switching from base64url JOSE to binary COSE (`-33%`).
3. [**`03_buffers_tls_and_legacy_silicon/`**](03_buffers_tls_and_legacy_silicon/) — Probe edge/proxy/WAF header limits for `HTTP 431`, configure `16–32 KB` buffers (`nginx_pqc_headers.conf`), and shield legacy silicon.
4. [**`04_dual_track_ciso_calendar/`**](04_dual_track_ciso_calendar/) — Verify local shipping crypto libraries (`OpenSSL 3.5+`, `OpenSSH 10.0+`, `Go 1.24+`) and track the 2026–2027 Dual-Track CISO calendar.

For the underlying architectural rationale and diagrams, see [`../patterns/`](../patterns/).
