# Troubleshooting

## Docker Is Missing or Not Running

Run:

```bash
make check-env
```

On macOS, start Docker Desktop. On Ubuntu, start the Docker daemon and ensure your user can run Docker without `sudo`.

## Build Takes a Long Time

The first build compiles OpenSSL, liboqs, oqs-provider, and NGINX. Several minutes is normal.

## Images Look Large

The final images use multi-stage Dockerfiles, so compiler packages and source trees are not kept in runtime images. Check current sizes with:

```bash
docker images | grep pqc-infra-lab
```

Docker image size output is per image and shared base layers may be counted more than once visually. A local Apple Silicon test build produced images around 130-184 MB each. If you see images around 1 GB or larger, rebuild after pulling the latest Dockerfile changes:

```bash
make build
```

## Build Cannot Download Sources

The Docker build needs internet access for OpenSSL, GitHub, and nginx.org. If you are behind a proxy, configure Docker Desktop or the Docker daemon proxy settings.

## No PQ Signature Algorithm Found

Run:

```bash
make list-algorithms
```

Then inspect:

```bash
certs/reports/algorithms.txt
```

If no ML-DSA, SLH-DSA, Dilithium, Falcon, or SPHINCS-like algorithm appears, oqs-provider did not build or load correctly.

## PQ Certificate Generation Works but NGINX Fails

This is a useful compatibility result. Check:

```bash
docker compose logs nginx-pq
certs/pq/leaf-metadata.txt
certs/reports/pq-cert-test.txt
```

Some TLS servers can use OQS OpenSSL for client tests but still fail to load unfamiliar X.509 key types.

## Hybrid KEX Group Not Found

Different OQS/OpenSSL builds use different names. The scripts try names such as `X25519MLKEM768` and `X25519Kyber768Draft00`.

Run:

```bash
make list-algorithms
```

Then search the TLS groups section for ML-KEM, Kyber, or hybrid group names.

## Endpoint Scan Fails

Confirm DNS, port reachability, and SNI:

```bash
make scan HOST=example.com PORT=443
```

The scanner saves raw TLS 1.2, TLS 1.3, and hybrid attempt outputs under `certs/reports/`.

## Current Environment Cannot Run Docker

You can still verify repository syntax:

```bash
bash -n scripts/*.sh
make help
```

Full lab validation requires Docker.
