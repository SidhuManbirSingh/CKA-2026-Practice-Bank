#!/bin/bash
set -e

kubectl create namespace q08-netpol --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace q08-netpol-frontend --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace q08-netpol kubernetes.io/metadata.name=q08-netpol --overwrite
kubectl label namespace q08-netpol-frontend kubernetes.io/metadata.name=q08-netpol-frontend --overwrite

cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
  namespace: q08-netpol
spec:
  replicas: 1
  selector:
    matchLabels:
      app: backend
  template:
    metadata:
      labels:
        app: backend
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
  name: backend-svc
  namespace: q08-netpol
spec:
  selector:
    app: backend
  ports:
  - port: 80
    targetPort: 80
---
apiVersion: v1
kind: Pod
metadata:
  name: frontend
  namespace: q08-netpol-frontend
  labels:
    app: frontend
spec:
  containers:
  - name: client
    image: busybox:1.36
    command: ["sh", "-c", "sleep 3600"]
EOF

mkdir -p /tmp/exam/q08-netpol

# Candidate 1: overly permissive (allows all)
cat <<EOF > /tmp/exam/q08-netpol/policy-a.yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-frontend-to-backend
  namespace: q08-netpol
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  ingress:
  - {}
EOF

# Candidate 2: wrong port (9090 instead of 80)
cat <<EOF > /tmp/exam/q08-netpol/policy-b.yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-frontend-to-backend
  namespace: q08-netpol
spec:
  podSelector:
    matchLabels:
      app: backend
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: q08-netpol-frontend
      podSelector:
        matchLabels:
          app: frontend
    ports:
    - protocol: TCP
      port: 9090
EOF

# Candidate 3: least-privilege with proper AND logic (single 'from' entry)
cat <<EOF > /tmp/exam/q08-netpol/policy-c.yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-frontend-to-backend
  namespace: q08-netpol
spec:
  podSelector:
    matchLabels:
      app: backend
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: q08-netpol-frontend
      podSelector:
        matchLabels:
          app: frontend
    ports:
    - protocol: TCP
      port: 80
EOF

echo "Setup completed for Q8 (q08-netpol)"
