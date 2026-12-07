# Read-Only Discovery Scripts

All scripts in this directory are strictly **read-only**—they query public TLS endpoints, cloud APIs, or local binary versions without modifying any keys, certificates, or infrastructure.

| Script | Purpose | Example |
| :--- | :--- | :--- |
| [`check_tls_chain.sh`](check_tls_chain.sh) | Depth-aware OpenSSL TLS chain audit flagging `ASN1 OID: prime256v1` (P-256) on Depth 0 Leaf & Depth 1+ Intermediate CAs | `./scripts/check_tls_chain.sh example.com` |
| [`pqc_inventory_audit.sh`](pqc_inventory_audit.sh) | All-in-one read-only scanner across live TLS, AWS (ACM & KMS), Google Cloud (Cloud KMS & Cert Manager), Azure (Key Vault), and local crypto libraries | `./scripts/pqc_inventory_audit.sh --domain example.com --aws --check-libraries` |
