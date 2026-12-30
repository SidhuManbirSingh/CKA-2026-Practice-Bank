#!/bin/bash
set -e

kubectl create namespace d02-pv-retain --dry-run=client -o yaml | kubectl apply -f -
kubectl delete pod manual-pod -n d02-pv-retain --ignore-not-found
kubectl delete pvc manual-pvc -n d02-pv-retain --ignore-not-found
kubectl delete pv manual-pv --ignore-not-found
echo "Setup completed for cka-006 Q2 (d02-pv-retain)"
