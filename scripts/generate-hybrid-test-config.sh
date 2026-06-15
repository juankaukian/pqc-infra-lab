#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/common.sh"

ensure_dirs
status "Detecting a hybrid PQ TLS group..."
group="$(choose_hybrid_group || true)"
[[ -n "${group}" ]] || fail "no supported hybrid TLS group was detected. Run make list-algorithms and inspect certs/reports/algorithms.txt."
printf '%s\n' "${group}" > "${REPORT_DIR}/selected-hybrid-group.txt"
status "Selected hybrid TLS group: ${group}"

