#!/bin/bash
set -e

kubectl create namespace q14-tls --dry-run=client -o yaml | kubectl apply -f -

TMPDIR=$(mktemp -d)
if command -v openssl >/dev/null 2>&1; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048     -keyout "$TMPDIR/tls.key" -out "$TMPDIR/tls.crt"     -subj "/CN=ckaquestion.k8s.local/O=CKA" >/dev/null 2>&1
  kubectl create secret tls nginx-tls -n q14-tls     --cert="$TMPDIR/tls.crt" --key="$TMPDIR/tls.key"     --dry-run=client -o yaml | kubectl apply -f -
fi
rm -rf "$TMPDIR"

cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config
  namespace: q14-tls
data:
  nginx.conf: |
    events {}
    http {
      server {
        listen 443 ssl;
        server_name ckaquestion.k8s.local;
        ssl_certificate /etc/nginx/tls/tls.crt;
        ssl_certificate_key /etc/nginx/tls/tls.key;
        ssl_protocols TLSv1.2 TLSv1.3;
        location / {
          return 200 "TLS OK\n";
        }
      }
    }
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-static
  namespace: q14-tls
spec:
  replicas: 1
  selector:
    matchLabels:
      app: nginx-static
  template:
    metadata:
      labels:
        app: nginx-static
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        ports:
        - containerPort: 443
        volumeMounts:
        - name: config
          mountPath: /etc/nginx/nginx.conf
          subPath: nginx.conf
        - name: tls
          mountPath: /etc/nginx/tls
          readOnly: true
      volumes:
      - name: config
        configMap:
          name: nginx-config
      - name: tls
        secret:
          secretName: nginx-tls
---
apiVersion: v1
kind: Service
metadata:
  name: nginx-static
  namespace: q14-tls
spec:
  selector:
    app: nginx-static
  ports:
  - port: 443
    targetPort: 443
EOF

echo "Setup completed for Q14 (q14-tls)"
