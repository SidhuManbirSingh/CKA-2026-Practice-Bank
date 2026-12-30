#!/bin/bash
set -e

kubectl create namespace d08-netpol-and --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace d08-client --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace d08-client role=trusted --overwrite
kubectl create namespace d08-untrusted --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: api
  namespace: d08-netpol-and
  labels:
    app: api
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
  name: api-svc
  namespace: d08-netpol-and
spec:
  selector:
    app: api
  ports:
  - port: 8080
    targetPort: 80
---
apiVersion: v1
kind: Pod
metadata:
  name: client
  namespace: d08-client
  labels:
    tier: frontend
spec:
  containers:
  - name: busybox
    image: busybox:1.36
    command: ["sleep", "3600"]
---
apiVersion: v1
kind: Pod
metadata:
  name: intruder
  namespace: d08-untrusted
  labels:
    tier: frontend
spec:
  containers:
  - name: busybox
    image: busybox:1.36
    command: ["sleep", "3600"]
EOF

kubectl delete networkpolicy allow-trusted-frontend -n d08-netpol-and --ignore-not-found
echo "Setup completed for cka-005 Q8 (d08-netpol-and)"
