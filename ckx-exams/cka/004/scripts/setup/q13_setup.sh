#!/bin/bash
set -e
kubectl create namespace q13-zero-trust --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace q13-zero-trust kubernetes.io/metadata.name=q13-zero-trust --overwrite

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: backend
  namespace: q13-zero-trust
  labels:
    role: backend
spec:
  containers:
  - name: nginx
    image: nginx:1.27-alpine
    ports:
    - containerPort: 80
---
apiVersion: v1
kind: Pod
metadata:
  name: frontend
  namespace: q13-zero-trust
  labels:
    role: frontend
spec:
  containers:
  - name: client
    image: busybox:1.36
    command: ["sleep", "3600"]
EOF
echo "Setup completed for Q13 (q13-zero-trust)"
