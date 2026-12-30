#!/bin/bash
set -e

kubectl create namespace q11-ingress --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: echo
  namespace: q11-ingress
spec:
  replicas: 1
  selector:
    matchLabels:
      app: echo
  template:
    metadata:
      labels:
        app: echo
    spec:
      containers:
      - name: echo
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: echo-service
  namespace: q11-ingress
spec:
  type: NodePort
  selector:
    app: echo
  ports:
  - port: 8080
    targetPort: 80
EOF

echo "Setup completed for Q11 (q11-ingress)"
