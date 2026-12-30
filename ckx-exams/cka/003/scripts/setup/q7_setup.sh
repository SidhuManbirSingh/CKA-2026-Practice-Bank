#!/bin/bash
set -e

kubectl create namespace q07-priority --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: q07-user-critical
value: 1000
globalDefault: false
description: "Highest existing user-defined PriorityClass for Q7"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: busybox-logger
  namespace: q07-priority
spec:
  replicas: 1
  selector:
    matchLabels:
      app: busybox-logger
  template:
    metadata:
      labels:
        app: busybox-logger
    spec:
      containers:
      - name: logger
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo 'logging...'; sleep 5; done"]
EOF

echo "Setup completed for Q7 (q07-priority)"
