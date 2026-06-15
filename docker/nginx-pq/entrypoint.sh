#!/usr/bin/env bash
set -euo pipefail

mode="${CERT_MODE:-classical}"
case "${mode}" in
  classical|pq) ;;
  *)
    printf '[pqc-lab] ERROR: CERT_MODE must be classical or pq, got %s\n' "${mode}" >&2
    exit 2
    ;;
esac

src="/lab/certs/${mode}"
cert="${src}/leaf-chain.pem"
key="${src}/leaf.key.pem"

if [[ ! -f "${cert}" || ! -f "${key}" ]]; then
  printf '[pqc-lab] ERROR: missing TLS material for mode %s. Run make %s-certs.\n' "${mode}" "${mode}" >&2
  exit 2
fi

install -m 0644 "${cert}" /etc/nginx/certs/tls.crt
install -m 0600 "${key}" /etc/nginx/certs/tls.key

openssl version -a
exec nginx -g 'daemon off;'
