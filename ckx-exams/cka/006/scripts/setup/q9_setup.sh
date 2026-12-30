#!/bin/bash
set -e

mkdir -p /tmp/exam
kubectl create namespace d09-taints --dry-run=client -o yaml | kubectl apply -f -

TARGET_NODE=$(kubectl get nodes --selector='!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}' 2>/dev/null || true)
if [[ -z "$TARGET_NODE" ]]; then
  TARGET_NODE=$(kubectl get nodes -o jsonpath='{.items[0].metadata.name}')
fi

echo "$TARGET_NODE" > /tmp/exam/d09_target_node.txt

kubectl label node "$TARGET_NODE" workload- >/dev/null 2>&1 || true
kubectl taint node "$TARGET_NODE" dedicated=true:NoSchedule- >/dev/null 2>&1 || true
kubectl delete pod dedicated-pod -n d09-taints --ignore-not-found

echo "Setup completed for cka-006 Q9 (d09-taints, target node: $TARGET_NODE)"
