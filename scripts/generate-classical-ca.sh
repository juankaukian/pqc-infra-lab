#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
status "Generating classical RSA root CA..."

run_openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out "${CLASSICAL_DIR}/ca.key.pem"
chmod 600 "${CLASSICAL_DIR}/ca.key.pem"

run_openssl req -new -x509 -days 3650 -sha256 \
  -key "${CLASSICAL_DIR}/ca.key.pem" \
  -out "${CLASSICAL_DIR}/ca.cert.pem" \
  -subj "/C=XX/O=pqc-infra-lab/OU=classical/CN=pqc-infra-lab classical root CA" \
  -addext "basicConstraints=critical,CA:TRUE,pathlen:1" \
  -addext "keyUsage=critical,keyCertSign,cRLSign" \
  -addext "subjectKeyIdentifier=hash"

{
  printf '# Classical CA metadata\n\n'
  run_openssl x509 -in "${CLASSICAL_DIR}/ca.cert.pem" -noout -subject -issuer -dates -fingerprint -sha256
  printf '\n## Certificate text\n'
  run_openssl x509 -in "${CLASSICAL_DIR}/ca.cert.pem" -noout -text
} > "${CLASSICAL_DIR}/ca-metadata.txt"

status "Wrote ${CLASSICAL_DIR}/ca.cert.pem"
