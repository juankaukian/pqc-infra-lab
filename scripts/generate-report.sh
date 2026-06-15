#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
out="${REPORT_DIR}/pqc-lab-report.md"
status "Generating lab report..."

summary_for() {
  local path="$1"
  if [[ -f "${path}" ]]; then
    grep -E 'Protocol|Cipher|Server Temp Key|Verify return code|Selected group|Selected signature algorithm|ERROR|error|failed' "${path}" || true
  else
    printf 'Not run yet.\n'
  fi
}

{
  printf '# PQC Infrastructure Lab Report\n\n'
  printf 'Generated: %s\n\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"

  printf '## OpenSSL and Provider Versions\n\n'
  run_openssl version -a || true
  printf '\n### Providers\n\n'
  run_openssl list -providers || true

  printf '\n## Available PQ Algorithms\n\n'
  if [[ -f "${REPORT_DIR}/algorithms.txt" ]]; then
    grep -E 'ml-kem|mlkem|kyber|ml-dsa|mldsa|dilithium|slh-dsa|slh_dsa|sphincs|x25519' "${REPORT_DIR}/algorithms.txt" || true
  else
    printf 'Run `make list-algorithms` to populate this section.\n'
  fi

  printf '\n## Classical Cert Test Summary\n\n'
  summary_for "${REPORT_DIR}/classical-tls-test.txt"

  printf '\n## PQ Cert Test Summary\n\n'
  summary_for "${REPORT_DIR}/pq-cert-test.txt"

  printf '\n## Hybrid KEX Test Summary\n\n'
  summary_for "${REPORT_DIR}/hybrid-kex-test.txt"

  printf '\n## Certificate Size Comparison\n\n'
  if [[ -f "${REPORT_DIR}/cert-size-comparison.md" ]]; then
    sed -n '/| Path |/,$p' "${REPORT_DIR}/cert-size-comparison.md"
  else
    printf 'Run `make compare-sizes` to populate this section.\n'
  fi

  printf '\n## Compatibility Matrix Placeholder\n\n'
  printf 'See `docs/compatibility-matrix.md`. Add evidence file paths as each client/server test is run.\n'

  printf '\n## Next Recommended Tests\n\n'
  printf -- '- Scan a representative public and internal TLS endpoint with `make scan HOST=... PORT=443`.\n'
  printf -- '- Try a Go and Java client against the classical and PQ cert endpoints.\n'
  printf -- '- Run kind and ingress tests from `k8s/README.md`.\n'
  printf -- '- Measure handshake byte size and latency for classical vs hybrid KEX.\n'

  printf '\n## Kubernetes Readiness Notes\n\n'
  printf 'Kubernetes TLS Secrets can store PQ certificate chains as bytes, but ingress controllers, service meshes, clients, and admission tooling may reject unfamiliar public key or signature algorithms. Treat PQ certificates as an internal compatibility test first. Hybrid TLS 1.3 key exchange is usually the lower-friction readiness target for near-term infrastructure experiments.\n'
} | tee "${out}"

status "Saved ${out}"

