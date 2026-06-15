#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
out="${REPORT_DIR}/pq-cert-test.txt"
require_file "${PQ_DIR}/ca.cert.pem" "run make pq-certs first"

status "Running PQ certificate TLS test against nginx-pq..."
{
  printf '# PQ certificate TLS test\n\n'
  printf 'Command: openssl s_client -connect nginx-pq:443 -servername localhost -tls1_3 -CAfile certs/pq/ca.cert.pem -verify_return_error\n\n'
  run_openssl s_client -connect nginx-pq:443 -servername localhost -tls1_3 \
    -CAfile "${PQ_DIR}/ca.cert.pem" -verify_return_error -showcerts </dev/null
} > "${out}" 2>&1 || {
  status "PQ certificate TLS test failed; full output saved to ${out}"
  cat "${out}"
  exit 1
}

grep -E 'Protocol|Cipher|Server Temp Key|Verify return code|Peer signing digest|Peer signature type' "${out}" || true
status "Saved ${out}"

