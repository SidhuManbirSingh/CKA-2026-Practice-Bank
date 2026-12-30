#!/bin/bash
set -e

kubectl create namespace d01-nodeport --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: catalog
  namespace: d01-nodeport
spec:
  replicas: 2
  selector:
    matchLabels:
      app: catalog
  template:
    metadata:
      labels:
        app: catalog
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
EOF

kubectl delete svc catalog-internal catalog-nodeport -n d01-nodeport --ignore-not-found
echo "Setup completed for cka-005 Q1 (d01-nodeport)"
