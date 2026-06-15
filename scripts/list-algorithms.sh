#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
out="${REPORT_DIR}/algorithms.txt"
status "Discovering OpenSSL/OQS algorithms..."

{
  printf '# OpenSSL and OQS algorithm discovery\n\n'
  printf '## OpenSSL version\n'
  run_openssl version -a || true
  printf '\n## Providers\n'
  run_openssl list -providers -verbose || true
  printf '\n## Signature algorithms\n'
  run_openssl list -signature-algorithms || true
  printf '\n## Public key algorithms\n'
  run_openssl list -public-key-algorithms || true
  printf '\n## KEM algorithms\n'
  run_openssl list -kem-algorithms || true
  printf '\n## TLS groups\n'
  available_tls_groups || true
  printf '\n## Readiness hints\n'
  all="$( (run_openssl list -signature-algorithms; run_openssl list -public-key-algorithms; run_openssl list -kem-algorithms; available_tls_groups) 2>/dev/null | tr '[:upper:]' '[:lower:]' )"
  for item in ml-kem mlkem kyber ml-dsa mldsa dilithium slh-dsa slh_dsa sphincs x25519mlkem x25519kyber; do
    if grep -q "${item}" <<<"${all}"; then
      printf '%-20s available\n' "${item}"
    else
      printf '%-20s not seen\n' "${item}"
    fi
  done
} | tee "${out}"

status "Saved ${out}"

