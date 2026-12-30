#!/bin/bash
set -e

SC=$(kubectl get pvc app-data -n d01-pvc -o jsonpath='{.spec.storageClassName}')
AM=$(kubectl get pvc app-data -n d01-pvc -o jsonpath='{.spec.accessModes[0]}')
SZ=$(kubectl get pvc app-data -n d01-pvc -o jsonpath='{.spec.resources.requests.storage}')
PHASE=$(kubectl get pvc app-data -n d01-pvc -o jsonpath='{.status.phase}')

if [[ "$SC" != "local-path" || "$AM" != "ReadWriteOnce" || "$SZ" != "1Gi" || "$PHASE" != "Bound" ]]; then
  echo "PVC mismatch: sc=$SC accessMode=$AM size=$SZ phase=$PHASE"
  exit 1
fi

echo "PVC app-data validation passed"
exit 0
