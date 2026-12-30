#!/bin/bash
set -e

kubectl create namespace d03-sc --dry-run=client -o yaml | kubectl apply -f -
kubectl delete pvc delayed-pvc -n d03-sc --ignore-not-found
kubectl delete storageclass delayed-local --ignore-not-found
echo "Setup completed for cka-006 Q3 (d03-sc)"
