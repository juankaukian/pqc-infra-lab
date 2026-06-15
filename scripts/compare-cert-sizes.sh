#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
out="${REPORT_DIR}/cert-size-comparison.md"
status "Comparing certificate artifact sizes..."

size_or_na() {
  local path="$1"
  if [[ -f "${path}" ]]; then
    wc -c < "${path}" | tr -d ' '
  else
    printf 'n/a'
  fi
}

{
  printf '# Certificate Size Comparison\n\n'
  printf '| Path | Key bytes | CSR bytes | Cert bytes | Chain bytes |\n'
  printf '|---|---:|---:|---:|---:|\n'
  printf '| classical | %s | %s | %s | %s |\n' \
    "$(size_or_na "${CLASSICAL_DIR}/leaf.key.pem")" \
    "$(size_or_na "${CLASSICAL_DIR}/leaf.csr.pem")" \
    "$(size_or_na "${CLASSICAL_DIR}/leaf.cert.pem")" \
    "$(size_or_na "${CLASSICAL_DIR}/leaf-chain.pem")"
  printf '| pq | %s | %s | %s | %s |\n' \
    "$(size_or_na "${PQ_DIR}/leaf.key.pem")" \
    "$(size_or_na "${PQ_DIR}/leaf.csr.pem")" \
    "$(size_or_na "${PQ_DIR}/leaf.cert.pem")" \
    "$(size_or_na "${PQ_DIR}/leaf-chain.pem")"
  printf '\nPrivate keys are lab material only. Do not commit generated keys.\n'
} | tee "${out}"

status "Saved ${out}"

