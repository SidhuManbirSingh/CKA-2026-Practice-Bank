#!/bin/bash
set -e

kubectl create namespace d04-sts --dry-run=client -o yaml | kubectl apply -f -

if ! kubectl get storageclass local-path >/dev/null 2>&1; then
  kubectl apply -f - <<'EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: local-path
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
EOF
fi

kubectl delete statefulset cache -n d04-sts --ignore-not-found
kubectl delete svc cache-svc -n d04-sts --ignore-not-found
kubectl delete pvc data-cache-0 data-cache-1 -n d04-sts --ignore-not-found
echo "Setup completed for cka-006 Q4 (d04-sts)"
