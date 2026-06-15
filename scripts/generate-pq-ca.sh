#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
status "Selecting a PQ signature algorithm for the CA..."

alg="$(detect_pq_signature_algorithm || true)"
[[ -n "${alg}" ]] || fail "no usable PQ signature algorithm was found. Run make list-algorithms and check oqs-provider availability."

status "Selected PQ CA signature key algorithm: ${alg}"
printf '%s\n' "${alg}" > "${PQ_DIR}/selected-signature-algorithm.txt"

run_openssl genpkey -algorithm "${alg}" -out "${PQ_DIR}/ca.key.pem"
chmod 600 "${PQ_DIR}/ca.key.pem"

run_openssl req -new -x509 -days 3650 \
  -key "${PQ_DIR}/ca.key.pem" \
  -out "${PQ_DIR}/ca.cert.pem" \
  -subj "/C=XX/O=pqc-infra-lab/OU=post-quantum/CN=pqc-infra-lab PQ root CA" \
  -addext "basicConstraints=critical,CA:TRUE,pathlen:1" \
  -addext "keyUsage=critical,keyCertSign,cRLSign" \
  -addext "subjectKeyIdentifier=hash"

{
  printf '# PQ CA metadata\n\n'
  printf 'Selected signature algorithm: %s\n\n' "${alg}"
  run_openssl x509 -in "${PQ_DIR}/ca.cert.pem" -noout -subject -issuer -dates -fingerprint -sha256
  printf '\n## Certificate text\n'
  run_openssl x509 -in "${PQ_DIR}/ca.cert.pem" -noout -text
} > "${PQ_DIR}/ca-metadata.txt"

status "Wrote ${PQ_DIR}/ca.cert.pem"
