#!/bin/bash
set -e

mkdir -p /tmp/exam
kubectl create namespace d04-ingress-tls --dry-run=client -o yaml | kubectl apply -f -

if command -v openssl >/dev/null 2>&1; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /tmp/exam/tls.key -out /tmp/exam/tls.crt \
    -subj "/CN=portal.example.org/O=cka-drill" >/dev/null 2>&1
fi

kubectl apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: d04-ingress-tls
spec:
  replicas: 1
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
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
  name: web-svc
  namespace: d04-ingress-tls
spec:
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: d04-ingress-tls
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api
  template:
    metadata:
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
  namespace: d04-ingress-tls
spec:
  selector:
    app: api
  ports:
  - port: 8080
    targetPort: 80
EOF

kubectl delete secret portal-tls -n d04-ingress-tls --ignore-not-found
kubectl delete ingress portal-ingress -n d04-ingress-tls --ignore-not-found
echo "Setup completed for cka-005 Q4 (d04-ingress-tls)"
