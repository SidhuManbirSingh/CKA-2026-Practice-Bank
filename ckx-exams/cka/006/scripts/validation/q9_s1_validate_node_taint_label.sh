#!/bin/bash
set -e

TARGET_NODE=$(cat /tmp/exam/d09_target_node.txt)
if [[ -z "$TARGET_NODE" ]]; then
  echo "Missing target node in /tmp/exam/d09_target_node.txt"
  exit 1
fi

LABEL=$(kubectl get node "$TARGET_NODE" -o jsonpath='{.metadata.labels.workload}')
if [[ "$LABEL" != "dedicated" ]]; then
  echo "Node $TARGET_NODE missing label workload=dedicated (got '$LABEL')"
  exit 1
fi

TAINTS=$(kubectl get node "$TARGET_NODE" -o jsonpath='{range .spec.taints[*]}{.key}={.value}:{.effect}{"\n"}{end}')
echo "$TAINTS" | grep -qx "dedicated=true:NoSchedule" || {
  echo "Node $TARGET_NODE missing taint dedicated=true:NoSchedule"
  exit 1
}

echo "Node label and taint validation passed ($TARGET_NODE)"
exit 0
