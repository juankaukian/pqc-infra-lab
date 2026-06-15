# Security Policy

`pqc-infra-lab` is a training and compatibility lab. It generates local test keys, runs local TLS services, and intentionally exercises experimental post-quantum cryptography support.

Do not use generated certificates, private keys, or container images from this repository as production trust material.

## Reporting Issues

Please open a GitHub issue for:

- unsafe defaults
- accidental secret exposure
- misleading security claims
- broken certificate validation behavior
- Docker or Kubernetes configuration that exposes more than the lab intends

For sensitive reports, avoid posting private keys, internal hostnames, production logs, or proprietary scan output in public issues.

## Scope

In scope:

- repository scripts
- Docker and Compose configuration
- Kubernetes example manifests
- documentation that could lead to unsafe use

Out of scope:

- cryptanalysis of PQC algorithms
- production support promises
- vulnerabilities in upstream OpenSSL, liboqs, oqs-provider, or NGINX unless this lab config makes them worse
