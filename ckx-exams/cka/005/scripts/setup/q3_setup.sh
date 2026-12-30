#!/bin/bash
set -e

kubectl create namespace d03-ingress --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: echo-app
  namespace: d03-ingress
spec:
  replicas: 2
  selector:
    matchLabels:
      app: echo
  template:
    metadata:
      labels:
        app: echo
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
  name: echo-svc
  namespace: d03-ingress
spec:
  type: ClusterIP
  selector:
    app: echo
  ports:
  - port: 8080
    targetPort: 80
EOF

kubectl delete ingress echo-ingress -n d03-ingress --ignore-not-found
echo "Setup completed for cka-005 Q3 (d03-ingress)"
