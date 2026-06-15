#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
printf '[pqc-lab] Removing generated certs and reports...\n'
find "${ROOT_DIR}/certs/classical" -type f ! -name '.gitkeep' -delete
find "${ROOT_DIR}/certs/pq" -type f ! -name '.gitkeep' -delete
find "${ROOT_DIR}/certs/reports" -type f ! -name '.gitkeep' -delete
printf '[pqc-lab] Done.\n'

