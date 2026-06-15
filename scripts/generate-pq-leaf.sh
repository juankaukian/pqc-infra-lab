#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
require_file "${PQ_DIR}/ca.cert.pem" "run generate-pq-ca.sh first"
require_file "${PQ_DIR}/ca.key.pem" "run generate-pq-ca.sh first"

alg="$(cat "${PQ_DIR}/selected-signature-algorithm.txt" 2>/dev/null || true)"
if [[ -z "${alg}" ]]; then
  alg="$(detect_pq_signature_algorithm || true)"
fi
[[ -n "${alg}" ]] || fail "no usable PQ signature algorithm was found for the leaf certificate."

status "Generating PQ leaf certificate with ${alg}..."

ext="${PQ_DIR}/leaf.ext"
cat > "${ext}" <<'EOF'
basicConstraints = CA:FALSE
keyUsage = digitalSignature
extendedKeyUsage = serverAuth, clientAuth
subjectAltName = DNS:localhost,DNS:nginx-pq,DNS:pq.local,IP:127.0.0.1
EOF

run_openssl genpkey -algorithm "${alg}" -out "${PQ_DIR}/leaf.key.pem"
chmod 600 "${PQ_DIR}/leaf.key.pem"

run_openssl req -new \
  -key "${PQ_DIR}/leaf.key.pem" \
  -out "${PQ_DIR}/leaf.csr.pem" \
  -subj "/C=XX/O=pqc-infra-lab/OU=post-quantum/CN=localhost" \
  -addext "subjectAltName=DNS:localhost,DNS:nginx-pq,DNS:pq.local,IP:127.0.0.1"

run_openssl x509 -req -days 825 \
  -in "${PQ_DIR}/leaf.csr.pem" \
  -CA "${PQ_DIR}/ca.cert.pem" \
  -CAkey "${PQ_DIR}/ca.key.pem" \
  -CAcreateserial \
  -out "${PQ_DIR}/leaf.cert.pem" \
  -extfile "${ext}"

cat "${PQ_DIR}/leaf.cert.pem" "${PQ_DIR}/ca.cert.pem" > "${PQ_DIR}/leaf-chain.pem"

{
  printf '# PQ leaf metadata\n\n'
  printf 'Selected signature algorithm: %s\n\n' "${alg}"
  run_openssl x509 -in "${PQ_DIR}/leaf.cert.pem" -noout -subject -issuer -dates -fingerprint -sha256
  printf '\n## Certificate text\n'
  run_openssl x509 -in "${PQ_DIR}/leaf.cert.pem" -noout -text
  printf '\n## CSR text\n'
  run_openssl req -in "${PQ_DIR}/leaf.csr.pem" -noout -text
} > "${PQ_DIR}/leaf-metadata.txt"

status "Wrote ${PQ_DIR}/leaf-chain.pem"

