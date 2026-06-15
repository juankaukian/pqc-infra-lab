# Kubernetes Optional Lab

The first target for `pqc-infra-lab` is local Docker. Kubernetes/kind support is optional and intended for follow-on compatibility tests.

## Suggested Flow

1. Build and generate certs locally:

```bash
make build
make classical-certs
make pq-certs
```

2. Create a kind cluster:

```bash
kind create cluster --config k8s/kind-cluster.yaml
kubectl apply -f k8s/namespace.yaml
```

3. Create TLS Secrets from generated material:

```bash
kubectl -n pqc-infra-lab create secret tls nginx-classical-tls \
  --cert=certs/classical/leaf-chain.pem \
  --key=certs/classical/leaf.key.pem

kubectl -n pqc-infra-lab create secret tls nginx-pq-tls \
  --cert=certs/pq/leaf-chain.pem \
  --key=certs/pq/leaf.key.pem
```

4. Deploy the sample workload:

```bash
kubectl apply -f k8s/nginx-deployment.yaml
kubectl apply -f k8s/nginx-service.yaml
kubectl apply -f k8s/ingress.yaml
```

## Readiness Questions

- Does the Kubernetes Secret accept the PQ cert and key bytes?
- Does your ingress controller load the PQ Secret?
- Does the ingress controller fail at config admission, reload, TLS startup, or client validation?
- Does your client validate the PQ chain?
- Are errors observable in controller logs and metrics?

Record evidence in `docs/compatibility-matrix.md`.

