#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
out="${REPORT_DIR}/classical-tls-test.txt"
require_file "${CLASSICAL_DIR}/ca.cert.pem" "run make classical-certs first"

status "Running classical TLS test against nginx-pq..."
{
  printf '# Classical TLS test\n\n'
  printf 'Command: openssl s_client -connect nginx-pq:443 -servername localhost -tls1_3 -CAfile certs/classical/ca.cert.pem -verify_return_error\n\n'
  run_openssl s_client -connect nginx-pq:443 -servername localhost -tls1_3 \
    -CAfile "${CLASSICAL_DIR}/ca.cert.pem" -verify_return_error -showcerts </dev/null
} > "${out}" 2>&1 || {
  status "Classical TLS test failed; full output saved to ${out}"
  cat "${out}"
  exit 1
}

grep -E 'Protocol|Cipher|Server Temp Key|Verify return code|Peer signing digest|Peer signature type' "${out}" || true
status "Saved ${out}"

