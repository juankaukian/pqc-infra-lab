#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
out="${REPORT_DIR}/hybrid-kex-test.txt"
group="$(cat "${REPORT_DIR}/selected-hybrid-group.txt" 2>/dev/null || choose_hybrid_group || true)"
[[ -n "${group}" ]] || fail "no hybrid TLS group available. Run make list-algorithms."

if [[ ! -f "${CLASSICAL_DIR}/leaf-chain.pem" || ! -f "${CLASSICAL_DIR}/leaf.key.pem" ]]; then
  status "Classical TLS certs missing; generating them for the local hybrid KEX probe..."
  "${ROOT_DIR}/scripts/generate-classical-ca.sh"
  "${ROOT_DIR}/scripts/generate-classical-leaf.sh"
fi

status "Running local TLS 1.3 hybrid KEX test with group ${group}..."
tmpdir="$(mktemp -d)"
trap 'if [[ -n "${server_pid:-}" ]]; then kill "${server_pid}" >/dev/null 2>&1 || true; fi; rm -rf "${tmpdir}"' EXIT

run_openssl s_server -quiet -accept 9443 \
  -cert "${CLASSICAL_DIR}/leaf-chain.pem" \
  -key "${CLASSICAL_DIR}/leaf.key.pem" \
  -www -tls1_3 -groups "${group}" > "${tmpdir}/server.log" 2>&1 &
server_pid=$!
sleep 1

{
  printf '# Hybrid KEX TLS 1.3 test\n\n'
  printf 'Selected group: %s\n\n' "${group}"
  printf '## Client output\n'
  run_openssl s_client -connect 127.0.0.1:9443 -servername localhost -tls1_3 \
    -groups "${group}" -CAfile "${CLASSICAL_DIR}/ca.cert.pem" -verify_return_error </dev/null
  printf '\n## Server output\n'
  cat "${tmpdir}/server.log"
} > "${out}" 2>&1 || {
  status "Hybrid KEX test failed; full output saved to ${out}"
  cat "${out}"
  exit 1
}

grep -E 'Protocol|Cipher|Server Temp Key|Verify return code' "${out}" || true
status "Saved ${out}"

