#!/bin/bash
set -e
kubectl create namespace q14-probes-oom --dry-run=client -o yaml | kubectl apply -f -

cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: buggy-web
  namespace: q14-probes-oom
spec:
  replicas: 1
  selector:
    matchLabels:
      app: buggy-web
  template:
    metadata:
      labels:
        app: buggy-web
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 80
        resources:
          requests:
            memory: 4Mi
          limits:
            memory: 6Mi
        readinessProbe:
          httpGet:
            path: /healthz
            port: 8080
          initialDelaySeconds: 2
          periodSeconds: 5
        livenessProbe:
          httpGet:
            path: /healthz
            port: 8080
          initialDelaySeconds: 5
          periodSeconds: 10
EOF
echo "Setup completed for Q14 (q14-probes-oom)"
