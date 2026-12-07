#!/usr/bin/env bash
# Aquana Press — ML-DSA-Audit (Blueprint 4: Local Cryptographic Library Baseline)
# Read-only check comparing locally installed OpenSSL, OpenSSH, and Go versions
# against the shipping post-quantum baselines covered in Episode 4:
#   - OpenSSL >= 3.5.0  (native FIPS 203 ML-KEM, FIPS 204 ML-DSA, SLH-DSA)
#   - OpenSSH >= 10.0   (default mlkem768x25519-sha256 hybrid KEX)
#   - Go      >= 1.24   (stdlib crypto/mlkem + hybrid TLS 1.3)
#
# Usage:
#   ./blueprints/04_dual_track_ciso_calendar/check_local_libraries.sh

set -euo pipefail

ver_ge() {
  # Returns 0 if version $1 >= $2 (numeric dot-separated)
  python3 - "$1" "$2" <<'PY'
import sys
def parse(v):
    out = []
    for part in v.split("."):
        digits = "".join(ch for ch in part if ch.isdigit())
        out.append(int(digits) if digits else 0)
    return tuple(out + [0, 0, 0])[:3]
sys.exit(0 if parse(sys.argv[1]) >= parse(sys.argv[2]) else 1)
PY
}

echo "=== [BLUEPRINT 4] Local Post-Quantum Library Baseline Check ==="

# 1. OpenSSL
if command -v openssl >/dev/null 2>&1; then
  ossl_raw="$(openssl version 2>&1 || true)"
  if [[ "$ossl_raw" == OpenSSL* ]]; then
    ossl_ver="$(echo "$ossl_raw" | awk '{print $2}')"
    if ver_ge "$ossl_ver" "3.5.0"; then
      echo "  [OK]   OpenSSL ${ossl_ver} (>= 3.5.0: native ML-KEM, ML-DSA & SLH-DSA)"
    else
      echo "  [UPG]  OpenSSL ${ossl_ver} (< 3.5.0 — upgrade for native FIPS 203/204)"
    fi
  else
    echo "  [INFO] openssl binary is '${ossl_raw}' (not OpenSSL 3.5+; e.g. macOS LibreSSL — install Homebrew openssl@3.5+)"
  fi
else
  echo "  [MISS] openssl not found on PATH"
fi

# 2. OpenSSH
if command -v ssh >/dev/null 2>&1; then
  ssh_raw="$(ssh -V 2>&1 || true)"
  ssh_ver="$(echo "$ssh_raw" | sed -n 's/^OpenSSH_\([0-9][0-9]*\.[0-9][0-9]*\).*/\1/p')"
  if [[ -n "$ssh_ver" ]]; then
    if ver_ge "$ssh_ver" "10.0"; then
      echo "  [OK]   OpenSSH ${ssh_ver} (>= 10.0: mlkem768x25519-sha256 default KEX)"
    else
      echo "  [UPG]  OpenSSH ${ssh_ver} (< 10.0 — upgrade for default hybrid ML-KEM KEX)"
    fi
  else
    echo "  [INFO] ssh version: ${ssh_raw}"
  fi
else
  echo "  [MISS] ssh not found on PATH"
fi

# 3. Go
if command -v go >/dev/null 2>&1; then
  go_raw="$(go version 2>&1 || true)"
  go_ver="$(echo "$go_raw" | sed -n 's/.*go\([0-9][0-9]*\.[0-9][0-9]*\).*/\1/p')"
  if [[ -n "$go_ver" ]]; then
    if ver_ge "$go_ver" "1.24"; then
      echo "  [OK]   Go ${go_ver} (>= 1.24: stdlib crypto/mlkem & hybrid TLS 1.3)"
    else
      echo "  [UPG]  Go ${go_ver} (< 1.24 — upgrade for stdlib crypto/mlkem)"
    fi
  else
    echo "  [INFO] go version: ${go_raw}"
  fi
else
  echo "  [SKIP] go not installed on this host"
fi
