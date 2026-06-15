# PQC Migration Readiness Checklist

Use this checklist to turn the lab into a real infrastructure assessment.

## Inventory

- Inventory public TLS endpoints.
- Inventory internal TLS endpoints.
- Inventory Kubernetes TLS Secrets.
- Inventory cert-manager Issuers and ClusterIssuers.
- Inventory ingress controllers and gateway APIs.
- Inventory mTLS and service mesh identities.
- Inventory long-lived certificates and data with long confidentiality lifetimes.
- Inventory TLS termination points in CDNs, load balancers, proxies, API gateways, and sidecars.

## Capability Checks

- Check TLS 1.3 support.
- Check crypto libraries and versions.
- Check OpenSSL, BoringSSL, Go, Java, Envoy, NGINX, Caddy, and curl behavior.
- Check whether certificate tooling can generate and parse PQ CSRs.
- Check whether monitoring and scanning tools can parse PQ certificates without crashing or misreporting.

## Lab Tests

- Test classical baseline certificates.
- Test hybrid key exchange with classical certificates.
- Test PQ certificates internally.
- Measure certificate size, chain size, and CSR size.
- Measure handshake byte size and latency.
- Record client/server failures as migration evidence.

## Migration Order

1. Build endpoint inventory.
2. Prioritize systems with long-lived sensitive data.
3. Confirm TLS 1.3 support.
4. Test hybrid KEX in non-production paths.
5. Expand testing to gateways, service meshes, and ingress.
6. Test PQ certificates internally where clients are controlled.
7. Define rollback and observability requirements.
8. Track vendor support and WebPKI timelines.
9. Document evidence in `docs/compatibility-matrix.md`.

## Decision Notes

Hybrid KEX is usually the near-term target. PQ certificates are important, but they affect identity, PKI, certificate validation, and trust stores. Treat them as a compatibility frontier before treating them as a production default.

