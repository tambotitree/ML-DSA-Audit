# ML-DSA-Audit

**Read-only TLS, multi-cloud (AWS, GCP, Azure) P-256 signing-key discovery, and post-quantum wire-budget readiness blueprints for migrating to NIST FIPS 204 (`ML-DSA`) & IETF RFC 9964.**

Companion public repository for **Aquana Press — *Ambient Thought***, **Series 010: Quantum Lattices (Episode 4: *The 4.5 KB Wire Catch*)**.

> **Safety First:** Every script in this repository is strictly **read-only**. Nothing modifies cloud keys, rotates certificates, or alters live infrastructure.

---

## Watch Series 010 — Quantum Lattices (*Ambient Thought*)

| Part | Episode | Video |
| :---: | :--- | :--- |
| **1/4** | **Shor's Algorithm:** The Geometry of Hidden Periodicity | [Watch on YouTube](https://youtu.be/cOqpn0ogxxI) |
| **2/4** | **Learning With Errors (LWE):** The Geometry of `b = As + e mod q` | [Watch on YouTube](https://youtu.be/7C3ze_2NLzs) |
| **3/4** | **NIST's Module Lattices:** Freezing `n = 256` and Stacking Rank `k` | [Watch on YouTube](https://youtu.be/ZDEPZygs9RQ) |
| **4/4** | **The 4.5 KB Wire Catch:** ML-DSA Signatures, RFC 9964, TLS & P-256 Audits | [Watch on YouTube](https://youtu.be/crv6dMdc6y4) |

---

## Research Memorandum

- **[Cryptography in the Age of AI (`papers/cryptography_in_the_age_of_ai.pdf`)](papers/cryptography_in_the_age_of_ai.pdf)** *(14 pp., Dec 7, 2026)* — Working research synthesis examining mathematical assumptions, computational realization, and the public evidence behind the accelerated 2026–2027 post-quantum transition (background for Episode 4 and our upcoming series ***The Mathematics We Thought We Knew: When Cryptographic Assumptions Fail***). See [`papers/README.md`](papers/README.md) for the reading map.

---

## Quick Start

```bash
git clone https://github.com/tambotitree/ML-DSA-Audit.git
cd ML-DSA-Audit
```

### 1. Inspect any live TLS certificate chain for P-256 (`prime256v1`)

Ahead of Chrome's **March 15, 2027** deadline to distrust P-256 Certificate Authority (CA) keys, check not only your leaf certificate (`Depth 0`), but every Intermediate CA (`Depth 1+`) above it:

```bash
./scripts/check_tls_chain.sh example.com api.example.com
```

Or run the raw one-liner shown on screen in Episode 4:

```bash
openssl s_client -connect yourdomain.com:443 -showcerts </dev/null \
  | openssl crl2pkcs7 -nocrl -certfile /dev/stdin \
  | openssl pkcs7 -print_certs -text -noout \
  | grep -E 'Subject:|Issuer:|ASN1 OID:'
```

### 2. Sweep P-256 signing keys across AWS, Google Cloud, and Azure

```bash
# Check live TLS chain + AWS ACM & KMS + GCP KMS & Cert Manager + Azure Key Vault
./scripts/pqc_inventory_audit.sh \
  --domain yourdomain.com \
  --aws \
  --gcp --project my-gcp-project \
  --azure --vault my-key-vault
```

Each flag is optional — run only the clouds you use (`--aws`, `--gcp`, `--azure`, `--domain`, or `--check-libraries`).

### 3. Check local cryptographic library baselines

Verify whether your workstation or server is already running post-quantum-ready releases (`OpenSSL 3.5+`, `OpenSSH 10.0+`, `Go 1.24+`):

```bash
./blueprints/04_dual_track_ciso_calendar/check_local_libraries.sh
```

---

## Repository Layout: Scripts, Blueprints & Architecture Patterns

```text
ML-DSA-Audit/
├── LICENSE                                # MIT License
├── README.md                              # Overview, Series 010 video links & quick start
├── scripts/
│   ├── README.md                          # Discovery script guide
│   ├── pqc_inventory_audit.sh             # All-in-one read-only TLS + AWS/GCP/Azure P-256 scanner
│   └── check_tls_chain.sh                 # Depth-aware OpenSSL P-256 (prime256v1) chain inspector
├── blueprints/
│   ├── README.md                          # Index of the Four Calm Engineering Blueprints
│   ├── 01_bff_opaque_cookies/             # Blueprint 1: BFF + 32 B opaque session cookies (< 4,096 B)
│   │   ├── README.md
│   │   └── check_cookie_budget.sh         # Inspects live Set-Cookie sizes against RFC 6265 4,096 B cap
│   ├── 02_binary_cose_over_jose/          # Blueprint 2: Binary COSE vs text JOSE (-33% base64url tax)
│   │   ├── README.md
│   │   └── wire_budget_calc.py            # Zero-dependency FIPS 204 + RFC 9964 wire-size calculator
│   ├── 03_buffers_tls_and_legacy_silicon/ # Blueprint 3: 16–32 KB buffers, TLS ClientHello & PQC gateways
│   │   ├── README.md
│   │   ├── test_header_buffer.sh          # Probes proxy/WAF/CDN for HTTP 431 at 1 KB .. 16 KB
│   │   └── nginx_pqc_headers.conf         # Reference nginx buffer & hybrid TLS configuration snippet
│   └── 04_dual_track_ciso_calendar/       # Blueprint 4: Dual-Track 2026–2027 CISO migration playbook
│       ├── README.md
│       ├── check_local_libraries.sh       # Audits OpenSSL 3.5+, OpenSSH 10.0+, Go 1.24+ on local host
│       └── ciso_readiness_checklist.md    # Track A (ML-KEM Now) + Track B (Mar 2027 P-384 & ML-DSA)
├── patterns/
│   ├── README.md                          # Index of post-quantum production architecture patterns
│   ├── bff_session_gateway.md             # Pattern 1: BFF opaque session gateway
│   ├── cose_binary_envelope.md            # Pattern 2: Binary COSE envelope & RFC 9964 AKP 32 B seeds
│   ├── pqc_terminating_gateway.md         # Pattern 3: PQC gateway shielding legacy silicon & HTTP buffers
│   └── crypto_agility_dual_track.md       # Pattern 4: Crypto-agile verifiers & dual-track rollout
└── papers/
    ├── README.md                          # Reading map & series context
    └── cryptography_in_the_age_of_ai.pdf  # Working research memorandum (14 pp., Dec 7, 2026)
```

---

## Key Standards Referenced

- **NIST FIPS 203** — Module-Lattice-Based Key-Encapsulation Mechanism Standard (`ML-KEM`, Aug 2024)
- **NIST FIPS 204** — Module-Lattice-Based Digital Signature Standard (`ML-DSA`, Aug 2024)
- **IETF RFC 9964** — Use of ML-DSA in JOSE and COSE (`AKP` key type & 32-byte compact seeds, May 2026)
- **IETF RFC 9881** — Internet X.509 Public Key Infrastructure: Algorithm Identifiers for ML-DSA
- **IETF RFC 6265** — HTTP State Management Mechanism (`4,096`-byte per-cookie ceiling)

---

## License

MIT License — see [LICENSE](LICENSE).  
© 2026 **Aquana Press · *Ambient Thought*** — *Rigorous mathematics, presented gently.*
