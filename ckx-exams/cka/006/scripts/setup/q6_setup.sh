#!/bin/bash
set -e

kubectl create namespace d06-resources --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-app
  namespace: d06-resources
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web-app
  template:
    metadata:
      labels:
        app: web-app
    spec:
      initContainers:
      - name: init-prep
        image: busybox:1.36
        command: ["sh", "-c", "echo preparing && sleep 1"]
      containers:
      - name: web
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
EOF

echo "Setup completed for cka-006 Q6 (d06-resources)"
