#!/bin/bash
set -e
kubectl create namespace q02-init-sidecar --dry-run=client -o yaml | kubectl apply -f -
echo "Setup completed for Q2 (q02-init-sidecar)"
