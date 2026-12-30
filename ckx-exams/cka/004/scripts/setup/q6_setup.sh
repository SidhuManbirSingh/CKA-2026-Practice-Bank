#!/bin/bash
set -e
kubectl create namespace q06-quotas --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-pdb
  namespace: q06-quotas
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web-pdb
  template:
    metadata:
      labels:
        app: web-pdb
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        resources:
          requests:
            cpu: 100m
            memory: 64Mi
          limits:
            cpu: 200m
            memory: 128Mi
EOF
echo "Setup completed for Q6 (q06-quotas)"
