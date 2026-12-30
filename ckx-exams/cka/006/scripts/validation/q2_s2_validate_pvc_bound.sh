#!/bin/bash
set -e

PHASE=$(kubectl get pvc manual-pvc -n d02-pv-retain -o jsonpath='{.status.phase}')
VOL=$(kubectl get pvc manual-pvc -n d02-pv-retain -o jsonpath='{.spec.volumeName}')

if [[ "$PHASE" != "Bound" || "$VOL" != "manual-pv" ]]; then
  echo "PVC mismatch: phase=$PHASE volumeName=$VOL"
  exit 1
fi

echo "PVC manual-pvc binding validation passed"
exit 0
