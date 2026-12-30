#!/bin/bash
set -e
kubectl create namespace q07-affinity --dry-run=client -o yaml | kubectl apply -f -

WORKER=$(kubectl get nodes --selector='!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
if [[ -z "$WORKER" ]]; then
  WORKER=$(kubectl get nodes -o jsonpath='{.items[0].metadata.name}')
fi
kubectl label node "$WORKER" disktype-q07=ssd --overwrite

echo "Setup completed for Q7 (q07-affinity) labeled $WORKER with disktype-q07=ssd"
