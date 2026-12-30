#!/bin/bash
set -e

kubectl create namespace d08-priority --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<'EOF'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: team-standard
value: 1000
globalDefault: false
description: "Existing user-defined priority class"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: batch-worker
  namespace: d08-priority
spec:
  replicas: 1
  selector:
    matchLabels:
      app: batch-worker
  template:
    metadata:
      labels:
        app: batch-worker
    spec:
      containers:
      - name: busybox
        image: busybox:1.36
        command: ["sleep", "3600"]
EOF

kubectl delete priorityclass high-priority-drill --ignore-not-found
echo "Setup completed for cka-006 Q8 (d08-priority)"
