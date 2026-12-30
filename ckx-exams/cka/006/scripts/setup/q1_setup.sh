#!/bin/bash
set -e

kubectl create namespace d01-pvc --dry-run=client -o yaml | kubectl apply -f -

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

kubectl delete pod app-pod -n d01-pvc --ignore-not-found
kubectl delete pvc app-data -n d01-pvc --ignore-not-found
echo "Setup completed for cka-006 Q1 (d01-pvc)"
