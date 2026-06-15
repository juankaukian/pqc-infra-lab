# pqc-infra-lab

A Docker-first lab for testing post-quantum TLS behavior from an infrastructure operator's point of view.

The goal is not to design new cryptography. The goal is to answer practical migration questions: what does my TLS stack advertise, what certificate formats load, what clients validate, what changes when a hybrid key exchange is forced, and what breaks before this gets anywhere near production.

The lab covers:

- Post-quantum-capable OpenSSL in an isolated container
- Classical and PQ certificate generation
- NGINX HTTPS with classical and PQ certificate chains
- TLS 1.3 hybrid post-quantum key exchange
- Endpoint scanning and migration-readiness reporting
- Optional Kubernetes/kind experiments

It is a training and readiness project, not production PKI.

## No Quantum Computer Needed

Post-quantum cryptography runs on normal classical computers. You do not need a quantum computer to generate PQ keys, issue PQ test certificates, or negotiate a PQ/hybrid TLS handshake. The point is to use algorithms believed to resist future cryptographically relevant quantum computers.

## Concepts in One Page

- **ML-KEM**: A NIST-standardized key encapsulation mechanism used for key agreement. In TLS, this is relevant to key exchange.
- **ML-DSA / SLH-DSA**: NIST-standardized signature algorithms. In this lab they are relevant to certificate and CSR signing experiments.
- **Hybrid TLS key exchange**: A TLS 1.3 key exchange that combines classical elliptic-curve security, such as X25519, with a PQ KEM, such as ML-KEM/Kyber. This is usually more practical today than replacing all public certificates with PQ-signed certificates.
- **PQ certificates**: X.509 certificates signed with PQ algorithms. These are useful for compatibility testing, but many clients, load balancers, ingress controllers, and browsers may reject them today.

## Requirements

- Docker
- Docker Compose plugin
- Make
- macOS with Docker Desktop, or Ubuntu server with Docker

The lab does not replace or modify your host OpenSSL. All OpenSSL/OQS commands run inside containers.

By default, the local HTTPS endpoint binds to `127.0.0.1:8443` only.

## macOS and Linux Support

The same Makefile and Docker Compose flow is intended to run on:

- macOS with Docker Desktop
- Ubuntu with Docker Engine and the Docker Compose plugin

Images build for the local Docker platform. On Apple Silicon that usually means Linux/ARM64; on typical Ubuntu servers that means Linux/AMD64. The lab does not depend on host OpenSSL, Homebrew OpenSSL, or system CA changes.

## Quick Start

```bash
make build
make list-algorithms
make classical-certs
make up-classical
make test-classical
make down
make pq-certs
make up-pq
make test-pq
make down
make test-hybrid-kex
make compare-sizes
make report
```

Reports and raw outputs are written under `certs/reports/`.

## Common Commands

```bash
make help
make build
make list-algorithms
make classical-certs
make pq-certs
make up-classical
make up-pq
make test-classical
make test-pq
make test-hybrid-kex
make scan HOST=example.com PORT=443
make compare-sizes
make report
make clean
make clean-certs
```

The local HTTPS endpoint is exposed on `https://localhost:8443` when NGINX is running.

## Outputs

- `certs/reports/algorithms.txt`
- `certs/reports/classical-tls-test.txt`
- `certs/reports/pq-cert-test.txt`
- `certs/reports/hybrid-kex-test.txt`
- `certs/reports/cert-size-comparison.md`
- `certs/reports/pqc-lab-report.md`
- `certs/reports/scan-${HOST}-${PORT}.txt`

## Security Warning

Generated keys and certificates are local test material only.

- Do not use generated keys in production.
- Do not commit generated private keys.
- Do not treat PQ-only certificates from this lab as browser-trusted or publicly deployable certificates.
- This lab is designed for controlled compatibility testing.
- Run `make clean-certs` before publishing, copying, or archiving the repository.

## Expected Failures

Some failures are useful evidence:

- Some OpenSSL/OQS provider versions use different algorithm names.
- Some clients may reject PQ certificates even when the server can load them.
- NGINX, ingress controllers, Envoy, Caddy, service meshes, and language TLS clients may differ sharply in what they accept.
- Public browser trust for PQ-only certificates is not expected.
- Hybrid KEX group names may appear as standardized names such as `X25519MLKEM768`, or older OQS names such as `X25519Kyber768Draft00`.

If a command fails, check `docs/troubleshooting.md` and the raw report file under `certs/reports/`.

## Build Notes

`docker/oqs-openssl/Dockerfile` builds OpenSSL 3.x, liboqs, and oqs-provider from source. This makes the lab portable, but the first build can take several minutes and needs internet access to fetch source code.

The OQS components are pinned to release tags by default so public runs are more reproducible. OpenSSL and NGINX source tarballs are checked against SHA-256 values in their Dockerfiles.

The final images use multi-stage builds so compiler toolchains and source trees do not stay in the runtime images. On an Apple Silicon Docker Desktop test run, the approximate local image sizes were:

- `pqc-infra-lab-oqs-openssl:local`: 130 MB
- `pqc-infra-lab-nginx-pq:local`: 132 MB
- `pqc-infra-lab-client:local`: 184 MB

Docker may report slightly different sizes by CPU architecture and base-image updates.

If Docker/network access is unavailable in the current environment, validate the repository structure with:

```bash
find . -maxdepth 3 -type f | sort
bash -n scripts/*.sh
make help
```

## Kubernetes

Kubernetes support is optional for first run. Start with Docker locally, then use `k8s/README.md` to test how TLS Secrets, ingress, and controller behavior handle classical and PQ chains.

## Before Publishing

Run:

```bash
make clean-certs
make release-check
```

The release check looks for generated lab material, `.DS_Store`, local paths, private-key markers, and obvious AI-attribution strings.
