#!/bin/bash
set -e

STAB=$(kubectl get hpa api-hpa -n d07-hpa -o jsonpath='{.spec.behavior.scaleDown.stabilizationWindowSeconds}')
if [[ "$STAB" != "30" ]]; then
  echo "Expected scaleDown.stabilizationWindowSeconds=30, got '$STAB'"
  exit 1
fi

echo "HPA scaleDown stabilization window validation passed"
exit 0
