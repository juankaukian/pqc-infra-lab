#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CERT_DIR="${ROOT_DIR}/certs"
CLASSICAL_DIR="${CERT_DIR}/classical"
PQ_DIR="${CERT_DIR}/pq"
REPORT_DIR="${CERT_DIR}/reports"

status() {
  printf '[pqc-lab] %s\n' "$*"
}

fail() {
  printf '[pqc-lab] ERROR: %s\n' "$*" >&2
  exit 1
}

if [[ "${PQC_LAB_CONTAINER:-0}" != "1" && "${PQC_LAB_ALLOW_HOST:-0}" != "1" ]]; then
  fail "OpenSSL lab scripts must run inside the Docker client container. Use make targets such as 'make list-algorithms' or 'make classical-certs'."
fi

ensure_dirs() {
  mkdir -p "${CLASSICAL_DIR}" "${PQ_DIR}" "${REPORT_DIR}"
}

require_file() {
  local path="$1"
  local hint="${2:-required file is missing}"
  [[ -f "${path}" ]] || fail "${hint}: ${path}"
}

run_openssl() {
  openssl "$@"
}

first_working_key_algorithm() {
  local tmpdir alg
  tmpdir="$(mktemp -d)"
  for alg in "$@"; do
    if run_openssl genpkey -algorithm "${alg}" -out "${tmpdir}/key.pem" >/dev/null 2>&1; then
      printf '%s\n' "${alg}"
      rm -rf "${tmpdir}"
      return 0
    fi
  done
  rm -rf "${tmpdir}"
  return 1
}

available_tls_groups() {
  if run_openssl list -tls-groups >/dev/null 2>&1; then
    run_openssl list -tls-groups
  elif run_openssl list -groups >/dev/null 2>&1; then
    run_openssl list -groups
  else
    {
      run_openssl list -kem-algorithms 2>/dev/null || true
      run_openssl list -public-key-algorithms 2>/dev/null || true
      run_openssl s_client -help 2>&1 | sed -n '/groups/,/cipher/p' || true
    } | grep -Ei 'MLKEM|ML-KEM|Kyber|X25519|SecP|P256|P384|P521|frodo|bike|p256_|p384_|p521_|x25519_|x448_' || true
  fi
}

choose_hybrid_group() {
  local groups candidates group
  groups="$(available_tls_groups | tr '[:upper:]' '[:lower:]')"
  candidates=(
    X25519MLKEM768
    X25519MLKEM768Draft00
    X25519Kyber768Draft00
    SecP256r1MLKEM768
    P256MLKEM768
    p256_kyber768
    x25519_kyber768
  )
  for group in "${candidates[@]}"; do
    if grep -qiE "(^|[^[:alnum:]_/-])${group}([^[:alnum:]_/-]|$)" <<<"${groups}"; then
      printf '%s\n' "${group}"
      return 0
    fi
  done
  return 1
}

detect_pq_signature_algorithm() {
  first_working_key_algorithm \
    mldsa65 mldsa44 mldsa87 ML-DSA-65 ML-DSA-44 ML-DSA-87 MLDSA65 MLDSA44 MLDSA87 \
    slhdsasha2128s slhdsashake128s slh_dsa_sha2_128s slh_dsa_shake_128s slh-dsa-sha2-128s slh-dsa-shake-128s \
    sphincssha2128fsimple sphincssha2128ssimple \
    dilithium3 dilithium2 dilithium5 falcon512 falcon1024
}
