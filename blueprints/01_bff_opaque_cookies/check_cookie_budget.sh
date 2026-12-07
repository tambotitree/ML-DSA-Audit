#!/usr/bin/env bash
# Aquana Press — ML-DSA-Audit (Blueprint 1: BFF + Opaque Session Cookies)
# Read-only check: fetches HTTP response headers from a URL and measures every
# Set-Cookie header against the RFC 6265 4,096-byte browser ceiling, plus
# estimates size if a JWT cookie grows by +4,326 bytes (Ed25519 -> ML-DSA-65).
#
# Usage:
#   ./blueprints/01_bff_opaque_cookies/check_cookie_budget.sh https://example.com

set -euo pipefail

if [[ $# -lt 1 || "$1" == "-h" || "$1" == "--help" ]]; then
  sed -n '2,9p' "$0"
  exit 0
fi

URL="$1"
echo "=== [BLUEPRINT 1] Set-Cookie Budget Audit: ${URL} ==="

headers="$(curl -sSI --max-time 15 "$URL" | tr -d '\r')"
found=0

while IFS= read -r line; do
  if [[ "$line" =~ ^[Ss][Ee][Tt]-[Cc][Oo][Oo][Kk][Ii][Ee]:[[:space:]]*(.*)$ ]]; then
    found=1
    val="${BASH_REMATCH[1]}"
    # RFC 6265 counts the name=value pair + attributes; measure full value length
    pair="${val%%;*}"
    cname="${pair%%=*}"
    nbytes=${#pair}
    projected=$((nbytes + 4326))
    status="OK"
    if (( nbytes > 4096 )); then
      status="[!] EXCEEDS 4,096 B RFC 6265 CAP TODAY"
    elif (( nbytes > 300 && projected > 4096 )); then
      status="[!] JWT-SIZED COOKIE: would reach ~${projected} B with ML-DSA-65 -> move to BFF!"
    fi
    printf "  Cookie %-28s | %5d B | %s\n" "$cname" "$nbytes" "$status"
  fi
done <<< "$headers"

if [[ $found -eq 0 ]]; then
  echo "  No Set-Cookie headers returned by unauthenticated HEAD request."
  echo "  (Tip: test your auth/session endpoint or pass a logged-in staging URL.)"
fi
