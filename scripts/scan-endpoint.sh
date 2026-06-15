#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
host="${1:-}"
port="${2:-443}"
[[ -n "${host}" ]] || fail "usage: scan-endpoint.sh HOST [PORT]"
[[ "${port}" =~ ^[0-9]{1,5}$ ]] || fail "PORT must be a number from 1 to 65535"
(( port >= 1 && port <= 65535 )) || fail "PORT must be a number from 1 to 65535"

safe_host="$(printf '%s' "${host}" | tr -c 'A-Za-z0-9._-' '_')"
base="${REPORT_DIR}/scan-${safe_host}-${port}"
out="${base}.txt"
raw12="${base}-tls12.raw.txt"
raw13="${base}-tls13.raw.txt"
rawhybrid="${base}-hybrid.raw.txt"
cert="${base}-leaf.pem"

status "Scanning ${host}:${port} with the PQ-capable OpenSSL client..."

run_probe() {
  local tls_flag="$1"
  local raw="$2"
  run_openssl s_client -connect "${host}:${port}" -servername "${host}" "${tls_flag}" -showcerts </dev/null > "${raw}" 2>&1 || true
}

run_probe -tls1_2 "${raw12}"
run_probe -tls1_3 "${raw13}"

awk '/-----BEGIN CERTIFICATE-----/{flag=1} flag{print} /-----END CERTIFICATE-----/{exit}' "${raw13}" > "${cert}" || true
if [[ ! -s "${cert}" ]]; then
  awk '/-----BEGIN CERTIFICATE-----/{flag=1} flag{print} /-----END CERTIFICATE-----/{exit}' "${raw12}" > "${cert}" || true
fi

hybrid_group="$(choose_hybrid_group || true)"
if [[ -n "${hybrid_group}" ]]; then
  run_openssl s_client -connect "${host}:${port}" -servername "${host}" -tls1_3 -groups "${hybrid_group}" </dev/null > "${rawhybrid}" 2>&1 || true
fi

tls13_supported="no"
grep -q 'Protocol *: TLSv1.3' "${raw13}" && tls13_supported="yes"

{
  printf '# Endpoint scan: %s:%s\n\n' "${host}" "${port}"
  printf 'OpenSSL client version: '
  run_openssl version
  printf 'TLS 1.2 attempted: yes\n'
  printf 'TLS 1.3 attempted: yes\n'
  printf 'TLS 1.3 supported: %s\n' "${tls13_supported}"
  printf 'Hybrid/PQ group negotiation attempted: %s\n' "$([[ -n "${hybrid_group}" ]] && printf 'yes (%s)' "${hybrid_group}" || printf 'no - no local hybrid group detected')"
  printf 'Raw TLS 1.2 output: %s\n' "${raw12}"
  printf 'Raw TLS 1.3 output: %s\n' "${raw13}"
  [[ -n "${hybrid_group}" ]] && printf 'Raw hybrid attempt output: %s\n' "${rawhybrid}"

  printf '\n## TLS 1.3 negotiation\n'
  grep -E 'Protocol|Cipher|Server Temp Key|Verify return code' "${raw13}" || true

  printf '\n## TLS 1.2 negotiation\n'
  grep -E 'Protocol|Cipher|Server Temp Key|Verify return code' "${raw12}" || true

  if [[ -s "${cert}" ]]; then
    printf '\n## Certificate summary\n'
    run_openssl x509 -in "${cert}" -noout -subject -issuer -dates || true
    run_openssl x509 -in "${cert}" -noout -text | grep -E 'Signature Algorithm|Public Key Algorithm|Public-Key|DNS:|IP Address:' || true
    printf '\nEndpoint appears classical-only: '
    if run_openssl x509 -in "${cert}" -noout -text | grep -Eiq 'ML-DSA|MLDSA|Dilithium|SLH|SPHINCS|Falcon|Kyber|ML-KEM|MLKEM'; then
      printf 'no - PQ-related certificate text was seen\n'
    else
      printf 'yes - no PQ certificate algorithms were seen in the leaf certificate\n'
    fi
  else
    printf '\nNo peer certificate could be extracted.\n'
  fi
} | tee "${out}"

status "Saved ${out}"
