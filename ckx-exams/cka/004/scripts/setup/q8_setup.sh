#!/bin/bash
set -e
kubectl create namespace q08-cluster-rbac --dry-run=client -o yaml | kubectl apply -f -
echo "Setup completed for Q8 (q08-cluster-rbac)"
