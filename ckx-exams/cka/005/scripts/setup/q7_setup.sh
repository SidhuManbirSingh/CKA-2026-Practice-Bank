#!/bin/bash
set -e

kubectl create namespace d07-deny --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: app
  namespace: d07-deny
  labels:
    app: app
spec:
  containers:
  - name: nginx
    image: nginx:1.27-alpine
EOF

kubectl delete networkpolicy default-deny-all -n d07-deny --ignore-not-found
echo "Setup completed for cka-005 Q7 (d07-deny)"
