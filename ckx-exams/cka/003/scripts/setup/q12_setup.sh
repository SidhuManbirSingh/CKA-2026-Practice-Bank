#!/bin/bash
set -e

kubectl create namespace q12-sc --dry-run=client -o yaml | kubectl apply -f -

# Ensure default StorageClass exists before the exam task switches it
if ! kubectl get storageclass local-path >/dev/null 2>&1; then
  cat <<EOF | kubectl apply -f -
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: local-path
  annotations:
    storageclass.kubernetes.io/is-default-class: "true"
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
EOF
fi

kubectl delete storageclass q12-local-storage --ignore-not-found=true

echo "Setup completed for Q12 (q12-sc)"
