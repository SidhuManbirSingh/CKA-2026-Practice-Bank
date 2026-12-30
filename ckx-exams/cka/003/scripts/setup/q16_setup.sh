#!/bin/bash
set -e

kubectl create namespace q16-troubleshoot --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  namespace: q16-troubleshoot
spec:
  replicas: 2
  selector:
    matchLabels:
      app: payments-api
  template:
    metadata:
      labels:
        app: payments-api
    spec:
      containers:
      - name: api
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: cfg
          mountPath: /etc/app
          readOnly: true
      volumes:
      - name: cfg
        configMap:
          name: payments-cfg
---
apiVersion: v1
kind: Service
metadata:
  name: payments-svc
  namespace: q16-troubleshoot
spec:
  selector:
    app: payment
  ports:
  - port: 80
    targetPort: 80
EOF

echo "Setup completed for Q16 (q16-troubleshoot)"
