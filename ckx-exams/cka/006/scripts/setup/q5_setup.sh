#!/bin/bash
set -e

kubectl create namespace d05-sidecar --dry-run=client -o yaml | kubectl apply -f -
kubectl delete pod log-pod -n d05-sidecar --ignore-not-found
echo "Setup completed for cka-006 Q5 (d05-sidecar)"
