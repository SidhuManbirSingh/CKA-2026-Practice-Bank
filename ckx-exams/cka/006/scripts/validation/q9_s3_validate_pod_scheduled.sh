#!/bin/bash
set -e

TARGET_NODE=$(cat /tmp/exam/d09_target_node.txt)
PHASE=$(kubectl get pod dedicated-pod -n d09-taints -o jsonpath='{.status.phase}')
NODE=$(kubectl get pod dedicated-pod -n d09-taints -o jsonpath='{.spec.nodeName}')

if [[ "$PHASE" != "Running" || "$NODE" != "$TARGET_NODE" ]]; then
  echo "Pod mismatch: phase=$PHASE node=$NODE (expected $TARGET_NODE)"
  exit 1
fi

echo "Pod scheduling validation passed"
exit 0
