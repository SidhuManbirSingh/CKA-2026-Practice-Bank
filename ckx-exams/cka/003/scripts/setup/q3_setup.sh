#!/bin/bash
set -e

kubectl create namespace q03-sidecar --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: webapp
  namespace: q03-sidecar
spec:
  replicas: 1
  selector:
    matchLabels:
      app: webapp
  template:
    metadata:
      labels:
        app: webapp
    spec:
      containers:
      - name: webapp
        image: busybox:1.36
        command: ["/bin/sh", "-c", "mkdir -p /var/log; while true; do echo 'webapp running' >> /var/log/webapp.log; sleep 2; done"]
EOF

echo "Setup completed for Q3 (q03-sidecar)"
