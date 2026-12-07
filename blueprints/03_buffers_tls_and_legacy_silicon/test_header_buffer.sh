#!/usr/bin/env bash
# Aquana Press — ML-DSA-Audit (Blueprint 3: Proxy & Edge Header Buffer Probe)
# Read-only staging/production probe: sends benign HEAD requests carrying
# synthetic X-PQC-Wire-Probe headers sized at 4 KB, 6 KB, 8 KB, and 16 KB
# to detect silent drops or HTTP 431/400/414 walls BEFORE deploying ML-DSA JWTs.
#
# Usage:
#   ./blueprints/03_buffers_tls_and_legacy_silicon/test_header_buffer.sh https://staging.example.com

set -euo pipefail

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  sed -n '2,9p' "$0"
  exit 0
fi

URL="$1"
echo "=== [BLUEPRINT 3] HTTP Header Buffer Probe: ${URL} ==="
echo "  (Simulating Ed25519 vs ML-DSA-65/87 Authorization header wire budgets)"

for sz in 1024 4600 6400 8400 16384; do
  payload="$(python3 -c "print('A' * ${sz})")"
  code="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 10 -I \
    -H "X-PQC-Wire-Probe: ${payload}" "$URL" || echo "ERR")"
  note="OK"
  if [[ "$code" == "431" || "$code" == "400" || "$code" == "413" || "$code" == "414" ]]; then
    note="[!] BLOCKED (raise proxy/CDN/ingress header buffer to 16-32 KB!)"
  elif [[ "$code" == "ERR" || "$code" == "000" ]]; then
    note="[!] CONNECTION RESET / DROPPED BY MIDDLEBOX"
  fi
  printf "  Header %-6d B -> HTTP %-3s  %s\n" "$sz" "$code" "$note"
done
