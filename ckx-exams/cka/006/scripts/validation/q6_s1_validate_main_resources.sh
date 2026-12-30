#!/bin/bash
set -e

RCPU=$(kubectl get deploy web-app -n d06-resources -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].resources.requests.cpu}')
RMEM=$(kubectl get deploy web-app -n d06-resources -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].resources.requests.memory}')
LCPU=$(kubectl get deploy web-app -n d06-resources -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].resources.limits.cpu}')
LMEM=$(kubectl get deploy web-app -n d06-resources -o jsonpath='{.spec.template.spec.containers[?(@.name=="web")].resources.limits.memory}')

if [[ "$RCPU" != "50m" || "$RMEM" != "64Mi" || "$LCPU" != "100m" || "$LMEM" != "128Mi" ]]; then
  echo "web container resources mismatch: req=$RCPU/$RMEM lim=$LCPU/$LMEM"
  exit 1
fi

echo "Main container resources validation passed"
exit 0
