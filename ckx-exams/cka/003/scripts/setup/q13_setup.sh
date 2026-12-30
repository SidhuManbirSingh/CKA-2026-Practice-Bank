#!/bin/bash
set -e

kubectl create namespace q13-nodeport --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nodeport-deployment
  namespace: q13-nodeport
spec:
  replicas: 2
  selector:
    matchLabels:
      app: nodeport-deployment
  template:
    metadata:
      labels:
        app: nodeport-deployment
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
EOF

kubectl delete svc nodeport-service -n q13-nodeport --ignore-not-found=true

echo "Setup completed for Q13 (q13-nodeport)"
