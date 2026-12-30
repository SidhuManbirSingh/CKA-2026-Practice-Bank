#!/bin/bash
set -e

kubectl create namespace d09-netpol-dns --dry-run=client -o yaml | kubectl apply -f -

kubectl apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: worker
  namespace: d09-netpol-dns
  labels:
    app: worker
spec:
  containers:
  - name: busybox
    image: busybox:1.36
    command: ["sleep", "3600"]
EOF

kubectl delete networkpolicy allow-dns-egress -n d09-netpol-dns --ignore-not-found
echo "Setup completed for cka-005 Q9 (d09-netpol-dns)"
