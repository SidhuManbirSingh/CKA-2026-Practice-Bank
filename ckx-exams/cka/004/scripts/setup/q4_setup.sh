#!/bin/bash
set -e
kubectl create namespace q04-statefulset --dry-run=client -o yaml | kubectl apply -f -

# Ensure a fast manual/local-path StorageClass exists for the StatefulSet
if ! kubectl get storageclass q04-sts-sc >/dev/null 2>&1; then
  cat <<EOF | kubectl apply -f -
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: q04-sts-sc
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
EOF
fi
echo "Setup completed for Q4 (q04-statefulset)"
