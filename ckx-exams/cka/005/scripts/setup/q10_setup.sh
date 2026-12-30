#!/bin/bash
set -e

kubectl create namespace d10-svc-fix --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments
  namespace: d10-svc-fix
spec:
  replicas: 2
  selector:
    matchLabels:
      app: payments
  template:
    metadata:
      labels:
        app: payments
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
  name: payments-svc
  namespace: d10-svc-fix
spec:
  type: ClusterIP
  selector:
    app: payment
  ports:
  - name: http
    port: 80
    targetPort: 8080
    protocol: TCP
EOF

echo "Setup completed for cka-005 Q10 (d10-svc-fix)"
