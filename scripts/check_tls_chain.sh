#!/usr/bin/env bash
# Aquana Press — ML-DSA-Audit
# Read-only TLS certificate chain inspector: flags P-256 (prime256v1) keys at
# Depth 0 (Leaf) and especially Depth 1+ (Intermediate CAs) ahead of Chrome's
# March 15, 2027 P-256 CA distrust deadline.
#
# Usage:
#   ./scripts/check_tls_chain.sh example.com [api.example.com ...]
#   ./scripts/check_tls_chain.sh --file domains.txt

set -euo pipefail

DOMAINS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --file)
      while IFS= read -r line; do
        line="${line%%#*}"
        line="$(echo "$line" | xargs)"
        [[ -n "$line" ]] && DOMAINS+=("$line")
      done < "$2"
      shift 2
      ;;
    -h|--help)
      sed -n '2,10p' "$0"
      exit 0
      ;;
    *)
      DOMAINS+=("$1")
      shift
      ;;
  esac
done

if [[ ${#DOMAINS[@]} -eq 0 ]]; then
  echo "Usage: $0 <domain> [domain2 ...] | --file <domains.txt>" >&2
  exit 1
fi

for domain in "${DOMAINS[@]}"; do
  host="${domain%%:*}"
  port="${domain##*:}"
  [[ "$port" == "$domain" ]] && port="443"

  echo "=== [TLS CHAIN] ${host}:${port} ==="
  chain_out="$(openssl s_client -connect "${host}:${port}" -servername "${host}" -showcerts </dev/null 2>/dev/null || true)"
  if [[ -z "$chain_out" || "$chain_out" != *"BEGIN CERTIFICATE"* ]]; then
    echo "  [ERR] Could not retrieve certificate chain from ${host}:${port}"
    continue
  fi

  printf "%s\n" "$chain_out" \
    | openssl crl2pkcs7 -nocrl -certfile /dev/stdin 2>/dev/null \
    | openssl pkcs7 -print_certs -text -noout 2>/dev/null \
    | awk '
        /^Certificate:/ {
          if (depth >= 0) emit();
          depth++;
          subj=""; iss=""; pk=""; oid=""; sig="";
        }
        /Subject:/ && subj=="" { sub(/^[ \t]+/, ""); subj=$0 }
        /Issuer:/  && iss==""  { sub(/^[ \t]+/, ""); iss=$0 }
        /Public-Key:/ && pk=="" { sub(/^[ \t]+/, ""); pk=$0 }
        /ASN1 OID:/ && oid=="" { sub(/^[ \t]+/, ""); oid=$0 }
        /Signature Algorithm:/ && sig=="" { sub(/^[ \t]+/, ""); sig=$0 }
        END { if (depth >= 0) emit(); }
        function emit() {
          role = (depth == 0) ? "Leaf" : "Intermediate/Root CA";
          flag = "";
          if (oid ~ /prime256v1|secp256r1/) {
            flag = (depth == 0) ? "  [NOTE: Leaf uses P-256]" : "  <-- [!] FLAG: CA uses P-256 (rotate to P-384+ before Mar 15, 2027!)";
          }
          printf "  Depth %d (%s)\n    %s\n    %s\n    %s | %s | %s%s\n", depth, role, subj, iss, pk, (oid=="" ? "non-EC" : oid), sig, flag;
        }
      ' depth=-1
done
