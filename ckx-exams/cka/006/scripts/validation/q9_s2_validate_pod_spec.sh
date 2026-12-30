#!/bin/bash
set -e

NS=$(kubectl get pod dedicated-pod -n d09-taints -o jsonpath='{.spec.nodeSelector.workload}')
if [[ "$NS" != "dedicated" ]]; then
  echo "Pod missing nodeSelector workload=dedicated (got '$NS')"
  exit 1
fi

TOL=$(kubectl get pod dedicated-pod -n d09-taints -o jsonpath='{range .spec.tolerations[*]}{.key}:{.operator}:{.value}:{.effect}{"\n"}{end}')
echo "$TOL" | grep -qx "dedicated:Equal:true:NoSchedule" || {
  echo "Pod missing matching Equal toleration dedicated=true:NoSchedule"
  exit 1
}

echo "Pod nodeSelector and toleration validation passed"
exit 0
