#!/bin/bash
set -e

LIM=$(kubectl get deploy oom-app -n d10-debug -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}')
# Convert Mi/Gi/Ki to Mi integer for comparison
case "$LIM" in
  *Mi) VAL=${LIM%Mi} ;;
  *Gi) VAL=$(( ${LIM%Gi} * 1024 )) ;;
  *Ki) VAL=$(( ${LIM%Ki} / 1024 )) ;;
  *)   VAL=0 ;;
esac

if [[ "$VAL" -lt 64 ]]; then
  echo "Expected oom-app memory limit >= 64Mi, got '$LIM'"
  exit 1
fi

READY=$(kubectl get deploy oom-app -n d10-debug -o jsonpath='{.status.readyReplicas}')
if [[ "$READY" != "1" ]]; then
  echo "Deployment oom-app is not Ready (readyReplicas=$READY)"
  exit 1
fi

echo "oom-app fix validation passed ($LIM)"
exit 0
