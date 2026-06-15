#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
require_file "${CLASSICAL_DIR}/ca.cert.pem" "run generate-classical-ca.sh first"
require_file "${CLASSICAL_DIR}/ca.key.pem" "run generate-classical-ca.sh first"

status "Generating classical ECDSA leaf certificate..."

ext="${CLASSICAL_DIR}/leaf.ext"
cat > "${ext}" <<'EOF'
basicConstraints = CA:FALSE
keyUsage = digitalSignature
extendedKeyUsage = serverAuth, clientAuth
subjectAltName = DNS:localhost,DNS:nginx-pq,DNS:pq.local,IP:127.0.0.1
EOF

run_openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out "${CLASSICAL_DIR}/leaf.key.pem"
chmod 600 "${CLASSICAL_DIR}/leaf.key.pem"

run_openssl req -new -sha256 \
  -key "${CLASSICAL_DIR}/leaf.key.pem" \
  -out "${CLASSICAL_DIR}/leaf.csr.pem" \
  -subj "/C=XX/O=pqc-infra-lab/OU=classical/CN=localhost" \
  -addext "subjectAltName=DNS:localhost,DNS:nginx-pq,DNS:pq.local,IP:127.0.0.1"

run_openssl x509 -req -days 825 -sha256 \
  -in "${CLASSICAL_DIR}/leaf.csr.pem" \
  -CA "${CLASSICAL_DIR}/ca.cert.pem" \
  -CAkey "${CLASSICAL_DIR}/ca.key.pem" \
  -CAcreateserial \
  -out "${CLASSICAL_DIR}/leaf.cert.pem" \
  -extfile "${ext}"

cat "${CLASSICAL_DIR}/leaf.cert.pem" "${CLASSICAL_DIR}/ca.cert.pem" > "${CLASSICAL_DIR}/leaf-chain.pem"

{
  printf '# Classical leaf metadata\n\n'
  run_openssl x509 -in "${CLASSICAL_DIR}/leaf.cert.pem" -noout -subject -issuer -dates -fingerprint -sha256
  printf '\n## Certificate text\n'
  run_openssl x509 -in "${CLASSICAL_DIR}/leaf.cert.pem" -noout -text
  printf '\n## CSR text\n'
  run_openssl req -in "${CLASSICAL_DIR}/leaf.csr.pem" -noout -text
} > "${CLASSICAL_DIR}/leaf-metadata.txt"

status "Wrote ${CLASSICAL_DIR}/leaf-chain.pem"

