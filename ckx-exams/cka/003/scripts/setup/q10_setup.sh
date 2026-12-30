#!/bin/bash
set -e

kubectl create namespace q10-gateway --dry-run=client -o yaml | kubectl apply -f -

# Install Gateway API CRDs v1.1.0 if not already present
if ! kubectl get crd gateways.gateway.networking.k8s.io >/dev/null 2>&1; then
  kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.1.0/standard-install.yaml
fi

kubectl wait --for=condition=established --timeout=60s crd/gatewayclasses.gateway.networking.k8s.io
kubectl wait --for=condition=established --timeout=60s crd/gateways.gateway.networking.k8s.io
kubectl wait --for=condition=established --timeout=60s crd/httproutes.gateway.networking.k8s.io

# Generate self-signed TLS secret (using openssl if available, else static fallback)
TMPDIR=$(mktemp -d)
if command -v openssl >/dev/null 2>&1; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048     -keyout "$TMPDIR/tls.key" -out "$TMPDIR/tls.crt"     -subj "/CN=gateway.web.k8s.local/O=CKA" >/dev/null 2>&1
  kubectl create secret tls web-tls -n q10-gateway     --cert="$TMPDIR/tls.crt" --key="$TMPDIR/tls.key"     --dry-run=client -o yaml | kubectl apply -f -
fi
rm -rf "$TMPDIR"

cat <<EOF | kubectl apply -f -
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: q10-nginx-class
spec:
  controllerName: example.net/nginx-gateway-controller
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-deployment
  namespace: q10-gateway
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: web-service
  namespace: q10-gateway
spec:
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web
  namespace: q10-gateway
spec:
  tls:
  - hosts:
    - gateway.web.k8s.local
    secretName: web-tls
  rules:
  - host: gateway.web.k8s.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: web-service
            port:
              number: 80
EOF

echo "Setup completed for Q10 (q10-gateway)"
