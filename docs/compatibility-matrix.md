# Compatibility Matrix

Use this file as a living evidence table. Link each result to a raw file in `certs/reports/`.

| Component | Classical cert works | PQ cert loads | PQ cert validates | Hybrid KEX works | Notes | Evidence file |
|---|---|---|---|---|---|---|
| OpenSSL client container | TBD | TBD | TBD | TBD | Baseline OQS-capable client | `certs/reports/*.txt` |
| nginx-pq container | TBD | TBD | N/A | TBD | Server load and handshake behavior | `certs/reports/classical-tls-test.txt`, `certs/reports/pq-cert-test.txt` |
| macOS curl | TBD | TBD | TBD | TBD | Usually uses platform TLS, not this lab OpenSSL | TBD |
| Ubuntu curl | TBD | TBD | TBD | TBD | Depends on distro OpenSSL and curl build | TBD |
| Go TLS client | TBD | TBD | TBD | TBD | Depends on Go version and crypto/tls support | TBD |
| Java TLS client | TBD | TBD | TBD | TBD | Depends on JDK/provider support | TBD |
| Kubernetes Secret | TBD | TBD | N/A | N/A | Secret can store bytes; consumers decide compatibility | TBD |
| nginx ingress | TBD | TBD | TBD | TBD | Controller image and OpenSSL build matter | TBD |
| Envoy Gateway | TBD | TBD | TBD | TBD | BoringSSL support varies by build/version | TBD |
| Caddy | TBD | TBD | TBD | TBD | Go TLS support matters | TBD |
| Cloudflare edge | TBD | TBD | TBD | TBD | Public edge behavior may change over time | TBD |

