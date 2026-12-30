#!/bin/bash
set -e

kubectl create namespace q09-taints --dry-run=client -o yaml | kubectl apply -f -

# Identify first worker node (fallback to any node if single-node)
WORKER=$(kubectl get nodes --selector='!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
if [[ -z "$WORKER" ]]; then
  WORKER=$(kubectl get nodes -o jsonpath='{.items[0].metadata.name}')
fi

mkdir -p /tmp/exam
echo "$WORKER" > /tmp/exam/q09-worker-node.txt

# Clean any prior taint from repeated setups
kubectl taint nodes "$WORKER" permission-q09- 2>/dev/null || true

echo "Setup completed for Q9 (q09-taints) using target worker: $WORKER"
