#!/bin/bash
set -e

kubectl create namespace d10-debug --dry-run=client -o yaml | kubectl apply -f -
kubectl delete configmap app-config -n d10-debug --ignore-not-found
kubectl delete secret api-secret -n d10-debug --ignore-not-found

kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: crash-app
  namespace: d10-debug
spec:
  replicas: 1
  selector:
    matchLabels:
      app: crash-app
  template:
    metadata:
      labels:
        app: crash-app
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "test -f /etc/app/app.conf && sleep 3600"]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: config-err-app
  namespace: d10-debug
spec:
  replicas: 1
  selector:
    matchLabels:
      app: config-err-app
  template:
    metadata:
      labels:
        app: config-err-app
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        env:
        - name: API_KEY
          valueFrom:
            secretKeyRef:
              name: api-secret
              key: API_KEY
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: oom-app
  namespace: d10-debug
spec:
  replicas: 1
  selector:
    matchLabels:
      app: oom-app
  template:
    metadata:
      labels:
        app: oom-app
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "sleep 3600"]
        resources:
          requests:
            memory: 2Mi
          limits:
            memory: 4Mi
EOF

echo "Setup completed for cka-006 Q10 (d10-debug)"
