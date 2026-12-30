#!/bin/bash
set -e

IMG=$(kubectl get pod app-pod -n d01-pvc -o jsonpath='{.spec.containers[0].image}')
PHASE=$(kubectl get pod app-pod -n d01-pvc -o jsonpath='{.status.phase}')

if [[ "$IMG" != "nginx:1.27-alpine" || "$PHASE" != "Running" ]]; then
  echo "Pod mismatch: image=$IMG phase=$PHASE"
  exit 1
fi

echo "Pod app-pod validation passed"
exit 0
