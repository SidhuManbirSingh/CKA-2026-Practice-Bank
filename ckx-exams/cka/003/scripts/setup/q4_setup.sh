#!/bin/bash
set -e

kubectl create namespace q04-resources --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api-worker
  namespace: q04-resources
spec:
  replicas: 3
  selector:
    matchLabels:
      app: api-worker
  template:
    metadata:
      labels:
        app: api-worker
    spec:
      initContainers:
      - name: init-setup
        image: busybox:1.36
        command: ["sh", "-c", "echo 'Initializing...' && sleep 1"]
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "sleep 3600"]
EOF

echo "Setup completed for Q4 (q04-resources)"
