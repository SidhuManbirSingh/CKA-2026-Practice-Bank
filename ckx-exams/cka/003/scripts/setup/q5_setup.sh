#!/bin/bash
set -e

kubectl create namespace q05-hpa --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-hpa
  namespace: q05-hpa
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web-hpa
  template:
    metadata:
      labels:
        app: web-hpa
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
        resources:
          requests:
            cpu: 100m
            memory: 64Mi
          limits:
            cpu: 200m
            memory: 128Mi
---
apiVersion: v1
kind: Service
metadata:
  name: web-hpa
  namespace: q05-hpa
spec:
  selector:
    app: web-hpa
  ports:
  - port: 80
    targetPort: 80
EOF

echo "Setup completed for Q5 (q05-hpa)"
