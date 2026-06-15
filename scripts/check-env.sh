#!/usr/bin/env bash
set -euo pipefail

printf '[pqc-lab] Checking host tooling...\n'
command -v docker >/dev/null 2>&1 || { printf '[pqc-lab] ERROR: docker is not installed or not in PATH.\n' >&2; exit 1; }
docker info >/dev/null 2>&1 || { printf '[pqc-lab] ERROR: Docker is not running. Start Docker Desktop or the Docker daemon.\n' >&2; exit 1; }
docker compose version >/dev/null 2>&1 || { printf '[pqc-lab] ERROR: docker compose plugin is missing.\n' >&2; exit 1; }
command -v make >/dev/null 2>&1 || { printf '[pqc-lab] ERROR: make is not installed.\n' >&2; exit 1; }
printf '[pqc-lab] OK: docker, docker compose, and make are available.\n'

