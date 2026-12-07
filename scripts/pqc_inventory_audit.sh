#!/usr/bin/env bash
# Aquana Press — ML-DSA-Audit (Series 010, Episode 4 Companion Script)
# Read-only discovery helper to find P-256 (prime256v1) TLS certificate chains,
# cloud signing keys across AWS, Google Cloud (GCP), and Azure, and local PQC
# library readiness.
#
# Usage:
#   ./scripts/pqc_inventory_audit.sh --domain example.com
#   ./scripts/pqc_inventory_audit.sh --aws
#   ./scripts/pqc_inventory_audit.sh --gcp --project my-gcp-project
#   ./scripts/pqc_inventory_audit.sh --azure --vault my-key-vault
#   ./scripts/pqc_inventory_audit.sh --check-libraries
#   ./scripts/pqc_inventory_audit.sh --domain example.com --aws --gcp --project my-proj --azure --vault my-kv

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOMAINS=()
RUN_AWS=0
RUN_GCP=0
RUN_AZURE=0
RUN_LIBS=0
GCP_PROJECT=""
AZURE_VAULT=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --domain)          DOMAINS+=("$2"); shift 2 ;;
    --aws)             RUN_AWS=1; shift ;;
    --gcp)             RUN_GCP=1; shift ;;
    --project)         GCP_PROJECT="$2"; shift 2 ;;
    --azure)           RUN_AZURE=1; shift ;;
    --vault)           AZURE_VAULT="$2"; shift 2 ;;
    --check-libraries) RUN_LIBS=1; shift ;;
    -h|--help)
      sed -n '2,15p' "$0"
      exit 0
      ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

check_tls_domain() {
  local domain="$1"
  if [[ -x "${SCRIPT_DIR}/check_tls_chain.sh" ]]; then
    "${SCRIPT_DIR}/check_tls_chain.sh" "$domain"
    return
  fi
  echo "=== [TLS CHAIN] ${domain}:443 ==="
  openssl s_client -connect "${domain}:443" -servername "${domain}" -showcerts </dev/null 2>/dev/null \
    | openssl crl2pkcs7 -nocrl -certfile /dev/stdin \
    | openssl pkcs7 -print_certs -text -noout \
    | awk '
        /Subject:/ { subj=$0 }
        /Issuer:/  { iss=$0 }
        /Public-Key:|ASN1 OID:/ {
          if ($0 ~ /prime256v1|secp256r1/) {
            print "  [!] P-256 FOUND -> " subj " | " iss " | " $0
          } else {
            print "  [ok] " subj " | " $0
          }
        }
      '
}

audit_aws() {
  echo "=== [AWS] ACM Certificates (EC_prime256v1) ==="
  if ! command -v aws >/dev/null 2>&1; then
    echo "  aws CLI not installed; skipping."
    return
  fi
  aws acm list-certificates \
    --query "CertificateSummaryList[?KeyAlgorithm=='EC_prime256v1'].[DomainName,KeyAlgorithm,CertificateArn]" \
    --output table || true

  echo "=== [AWS] KMS Signing Keys (ECC_NIST_P256) ==="
  for key_id in $(aws kms list-keys --query "Keys[].KeyId" --output text 2>/dev/null || true); do
    info=$(aws kms describe-key --key-id "$key_id" \
      --query "KeyMetadata.[KeyId,KeySpec,KeyUsage,KeyState,Description]" \
      --output text 2>/dev/null || true)
    if [[ "$info" == *"ECC_NIST_P256"* && "$info" == *"Enabled"* ]]; then
      echo "  [!] P-256 KMS KEY: $info"
    fi
  done
}

audit_gcp() {
  echo "=== [GCP] Cloud KMS P-256 Signing Keys & Certificate Manager ==="
  if ! command -v gcloud >/dev/null 2>&1; then
    echo "  gcloud CLI not installed; skipping."
    return
  fi
  local proj_flag=()
  [[ -n "$GCP_PROJECT" ]] && proj_flag=(--project "$GCP_PROJECT")

  for loc in $(gcloud kms locations list ${proj_flag[@]+"${proj_flag[@]}"} --format="value(locationId)" 2>/dev/null || true); do
    for ring in $(gcloud kms keyrings list --location "$loc" ${proj_flag[@]+"${proj_flag[@]}"} --format="value(name)" 2>/dev/null || true); do
      gcloud kms keys list --location "$loc" --keyring "$ring" ${proj_flag[@]+"${proj_flag[@]}"} \
        --filter="versionTemplate.algorithm:EC_SIGN_P256" \
        --format="table(name,purpose,versionTemplate.algorithm)" 2>/dev/null || true
    done
  done

  gcloud certificate-manager certificates list ${proj_flag[@]+"${proj_flag[@]}"} \
    --format="table(name,sanDnsnames,managed.state)" 2>/dev/null || true
}

audit_azure() {
  echo "=== [Azure] Key Vault P-256 Keys & Certificates ==="
  if ! command -v az >/dev/null 2>&1; then
    echo "  az CLI not installed; skipping."
    return
  fi
  if [[ -z "$AZURE_VAULT" ]]; then
    echo "  Pass --vault <vault-name> to inspect an Azure Key Vault."
    return
  fi
  echo "  -- Keys with curve P-256 --"
  az keyvault key list --vault-name "$AZURE_VAULT" \
    --query "[?attributes.enabled].{name:name,kid:kid}" -o tsv 2>/dev/null \
    | while read -r name kid; do
        crv=$(az keyvault key show --id "$kid" --query "key.crv" -o tsv 2>/dev/null || true)
        if [[ "$crv" == "P-256" ]]; then
          echo "  [!] P-256 Key Vault key: $name ($kid)"
        fi
      done
  echo "  -- Certificates --"
  az keyvault certificate list --vault-name "$AZURE_VAULT" \
    --query "[].{name:name,enabled:attributes.enabled,expires:attributes.expires}" -o table 2>/dev/null || true
}

if [[ ${#DOMAINS[@]} -eq 0 && $RUN_AWS -eq 0 && $RUN_GCP -eq 0 && $RUN_AZURE -eq 0 && $RUN_LIBS -eq 0 ]]; then
  echo "No targets specified. Run with --help for examples."
  exit 0
fi

if [[ $RUN_LIBS -eq 1 && -x "${SCRIPT_DIR}/../blueprints/04_dual_track_ciso_calendar/check_local_libraries.sh" ]]; then
  "${SCRIPT_DIR}/../blueprints/04_dual_track_ciso_calendar/check_local_libraries.sh"
fi
if [[ ${#DOMAINS[@]} -gt 0 ]]; then
  for d in "${DOMAINS[@]}"; do
    check_tls_domain "$d"
  done
fi
if [[ $RUN_AWS -eq 1 ]]; then audit_aws; fi
if [[ $RUN_GCP -eq 1 ]]; then audit_gcp; fi
if [[ $RUN_AZURE -eq 1 ]]; then audit_azure; fi
