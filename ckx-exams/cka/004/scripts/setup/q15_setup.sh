#!/bin/bash
set -e
kubectl create namespace q15-svc-debug --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: catalog
  namespace: q15-svc-debug
spec:
  replicas: 2
  selector:
    matchLabels:
      app: catalog
      tier: web
  template:
    metadata:
      labels:
        app: catalog
        tier: web
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - name: http
          containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: catalog-svc
  namespace: q15-svc-debug
spec:
  selector:
    app: catalogues
    tier: api
  ports:
  - name: http
    port: 80
    targetPort: 8080
EOF
echo "Setup completed for Q15 (q15-svc-debug)"
