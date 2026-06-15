# Concepts

## Classical Cryptography

Classical TLS deployments commonly use RSA or ECDSA certificates and elliptic-curve key exchange such as X25519 or P-256. This is the world most infrastructure operates in today.

## Post-Quantum Cryptography

Post-quantum cryptography means cryptographic algorithms designed to run on normal computers while resisting attacks from future cryptographically relevant quantum computers.

You do not need a quantum computer to use PQC. The algorithms are classical software and can run in OpenSSL, TLS stacks, HSMs, clients, servers, and Kubernetes infrastructure when those components support them.

## Harvest Now, Decrypt Later

An attacker can record encrypted traffic today and try to decrypt it later if quantum computers break the key exchange that protected the session. This matters most for data with a long confidentiality lifetime.

Hybrid TLS key exchange is a practical mitigation path because it protects the session secret with both a classical algorithm and a PQ KEM.

## TLS Certificates vs TLS Key Exchange

TLS uses certificates for identity and signatures. TLS key exchange creates the shared session secret.

These are different migration tracks:

- Certificate signatures: RSA/ECDSA today, ML-DSA or SLH-DSA in PQ experiments.
- Key exchange: X25519/P-256 today, ML-KEM or hybrid X25519+ML-KEM in PQ experiments.

You can test hybrid key exchange while still using classical certificates.

## Why Hybrid KEX Matters

Hybrid KEX lets platforms test PQ confidentiality protection without immediately replacing public PKI, browser trust, certificate tooling, or every certificate validation path.

For infrastructure teams, this is often the first realistic migration test:

- OpenSSL/provider support
- load balancer and proxy support
- handshake size changes
- TLS 1.3 compatibility
- client fallback behavior
- observability and troubleshooting

## Why PQ Certificates Are Harder

PQ certificates stress more parts of the ecosystem:

- X.509 parsers need to understand new algorithm identifiers.
- TLS servers must load larger or unfamiliar keys.
- Clients must validate unfamiliar signatures.
- Certificate management tools must generate CSRs and issue compatible chains.
- Ingress controllers and service meshes may reject chains before traffic is served.
- Public browser/WebPKI trust is not expected for PQ-only certificates today.

Use PQ certificates as an internal compatibility test, not as a production trust model.

